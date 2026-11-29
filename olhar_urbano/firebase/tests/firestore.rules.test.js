const {readFileSync} = require('node:fs');
const {after, afterEach, before, beforeEach, test} = require('node:test');
const {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} = require('@firebase/rules-unit-testing');
const {
  Timestamp,
  deleteDoc,
  doc,
  getDoc,
  setDoc,
  updateDoc,
} = require('firebase/firestore');

const projectId = 'olhar-urbano-rules-test';
const now = Timestamp.fromDate(new Date('2026-11-29T12:00:00Z'));
let testEnv;

function profile(role) {
  return {
    nome: 'Pessoa de teste',
    email: `${role}@example.test`,
    role,
    criadoEm: now,
  };
}

function occurrence(userId = 'citizen') {
  return {
    userId,
    categoryId: 'infraestrutura',
    descricao: 'Buraco extenso prejudicando a passagem de pedestres.',
    lat: -22.5643,
    lng: -47.4017,
    bairro: 'Centro',
    status: 'registrada',
    criadoEm: now,
    atualizadoEm: now,
  };
}

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId,
    firestore: {
      rules: readFileSync('firestore.rules', 'utf8'),
      host: '127.0.0.1',
      port: 8080,
    },
  });
});

beforeEach(async () => {
  await testEnv.clearFirestore();
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, 'users/citizen'), profile('citizen'));
    await setDoc(doc(db, 'users/manager'), profile('manager'));
    await setDoc(doc(db, 'users/admin'), profile('admin'));
    await setDoc(doc(db, 'occurrences/occurrence-1'), occurrence());
  });
});

afterEach(async () => {
  await testEnv.clearFirestore();
});

after(async () => {
  await testEnv.cleanup();
});

test('cidadão cria somente a própria ocorrência registrada e válida', async () => {
  const db = testEnv.authenticatedContext('citizen').firestore();
  await assertSucceeds(setDoc(doc(db, 'occurrences/occurrence-2'), occurrence()));
  await assertFails(
    setDoc(doc(db, 'occurrences/occurrence-3'), occurrence('other-user')),
  );
});

test('cidadão não altera status nem apaga ocorrência', async () => {
  const db = testEnv.authenticatedContext('citizen').firestore();
  await assertFails(updateDoc(doc(db, 'occurrences/occurrence-1'), {status: 'resolvida'}));
  await assertFails(deleteDoc(doc(db, 'occurrences/occurrence-1')));
});

test('gestor atualiza status e administrador pode apagar ocorrência', async () => {
  const managerDb = testEnv.authenticatedContext('manager').firestore();
  await assertSucceeds(
    updateDoc(doc(managerDb, 'occurrences/occurrence-1'), {
      status: 'em_analise',
      atualizadoEm: now,
    }),
  );

  const adminDb = testEnv.authenticatedContext('admin').firestore();
  await assertSucceeds(deleteDoc(doc(adminDb, 'occurrences/occurrence-1')));
});

test('usuário não pode se autopromover, mas cria seu perfil citizen', async () => {
  const db = testEnv.authenticatedContext('new-citizen').firestore();
  await assertSucceeds(setDoc(doc(db, 'users/new-citizen'), profile('citizen')));

  const promotionDb = testEnv.authenticatedContext('self-admin').firestore();
  await assertFails(setDoc(doc(promotionDb, 'users/self-admin'), profile('admin')));
});

test('apenas gestor ou admin cria registros de auditoria', async () => {
  const auditLog = {
    actorId: 'manager',
    action: 'status_changed',
    targetCollection: 'occurrences',
    targetId: 'occurrence-1',
    criadoEm: now,
  };
  const managerDb = testEnv.authenticatedContext('manager').firestore();
  await assertSucceeds(setDoc(doc(managerDb, 'audit_logs/audit-1'), auditLog));

  const citizenDb = testEnv.authenticatedContext('citizen').firestore();
  await assertFails(
    setDoc(doc(citizenDb, 'audit_logs/audit-2'), {
      ...auditLog,
      actorId: 'citizen',
    }),
  );
});

test('conteúdo exige autenticação conforme contrato documentado', async () => {
  const db = testEnv.unauthenticatedContext().firestore();
  await assertFails(getDoc(doc(db, 'occurrences/occurrence-1')));
});
