const {readFileSync} = require('node:fs');
const assert = require('node:assert/strict');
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
  getDocs,
  collection,
  query,
  setDoc,
  updateDoc,
  where,
  writeBatch,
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
    visivel: true,
    impacto: 'medio',
    apoiosCount: 0,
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
    await setDoc(doc(db, 'users/other-citizen'), profile('other-citizen'));
    await setDoc(doc(db, 'users/manager'), profile('manager'));
    await setDoc(doc(db, 'users/admin'), profile('admin'));
    await setDoc(doc(db, 'users/claim-admin'), profile('admin'));
    await setDoc(doc(db, 'occurrences/occurrence-1'), occurrence());
    await setDoc(doc(db, 'occurrences/occurrence-hidden'), {
      ...occurrence(),
      visivel: false,
    });
    await setDoc(doc(db, 'categories/infraestrutura'), {
      nome: 'Infraestrutura',
      icone: 'route',
      cor: '#D9534F',
      ativa: true,
    });
    await setDoc(doc(db, 'statuses/registrada'), {
      nome: 'Registrada',
      cor: '#D9534F',
      ordem: 1,
    });
    await setDoc(doc(db, 'works/work-1'), {
      titulo: 'Calçada em reforma',
      descricao: 'Reforma da calçada central.',
      lat: -22.5643,
      lng: -47.4017,
      status: 'em_andamento',
      criadoPor: 'manager',
      criadoEm: now,
    });
    await setDoc(doc(db, 'road_blocks/road-block-1'), {
      titulo: 'Interdição parcial',
      criadoPor: 'manager',
      criadoEm: now,
    });
    await setDoc(doc(db, 'supports/occurrence-1_other'), {
      occurrenceId: 'occurrence-1',
      userId: 'other',
      criadoEm: now,
    });
    await setDoc(doc(db, 'notifications/notification-1'), {
      userId: 'citizen',
      occurrenceId: 'occurrence-1',
      mensagem: 'Sua ocorrência foi atualizada.',
      lida: false,
      criadoEm: now,
    });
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

test('ocorrência valida impacto e URL Cloudinary limitada', async () => {
  const db = testEnv.authenticatedContext('citizen').firestore();
  await assertSucceeds(
    setDoc(doc(db, 'occurrences/with-photo'), {
      ...occurrence(),
      photoUrl: 'https://res.cloudinary.com/demo/image/upload/photo.jpg',
    }),
  );
  await assertFails(
    setDoc(doc(db, 'occurrences/external-photo'), {
      ...occurrence(),
      photoUrl: 'https://example.com/photo.jpg',
    }),
  );
  await assertFails(
    setDoc(doc(db, 'occurrences/invalid-impact'), {
      ...occurrence(),
      impacto: 'critico',
    }),
  );
  await assertFails(
    setDoc(doc(db, 'occurrences/oversized-photo-url'), {
      ...occurrence(),
      photoUrl: `https://res.cloudinary.com/demo/image/upload/${'x'.repeat(2050)}`,
    }),
  );
  await assertSucceeds(
    setDoc(doc(db, 'occurrences/positive'), {
      ...occurrence(),
      categoryId: 'pontos_positivos',
    }),
  );
});

test('cidadão não altera status nem apaga ocorrência', async () => {
  const db = testEnv.authenticatedContext('citizen').firestore();
  await assertFails(updateDoc(doc(db, 'occurrences/occurrence-1'), {status: 'resolvida'}));
  await assertFails(deleteDoc(doc(db, 'occurrences/occurrence-1')));
});

test('gestor altera status somente com auditoria atômica e admin pode apagar', async () => {
  const managerDb = testEnv.authenticatedContext('manager').firestore();
  const before = {
    status: 'registrada',
    visivel: true,
    moderationStatus: 'normal',
  };
  const after = {...before, status: 'em_analise'};
  const batch = writeBatch(managerDb);
  batch.update(doc(managerDb, 'occurrences/occurrence-1'), {
    status: after.status,
    atualizadoEm: now,
    lastAuditLogId: 'audit-status-1',
    lastNotificationId: 'notification-status-1',
  });
  batch.set(doc(managerDb, 'audit_logs/audit-status-1'), {
    actorId: 'manager',
    action: 'status_alterado',
    targetCollection: 'occurrences',
    targetId: 'occurrence-1',
    criadoEm: now,
    before,
    after,
  });
  batch.set(doc(managerDb, 'notifications/notification-status-1'), {
    userId: 'citizen',
    occurrenceId: 'occurrence-1',
    mensagem: 'O status da sua ocorrência foi atualizado.',
    lida: false,
    criadoEm: now,
  });
  await assertSucceeds(batch.commit());

  await assertFails(
    updateDoc(doc(managerDb, 'occurrences/occurrence-1'), {
      status: 'resolvida',
      atualizadoEm: now,
      lastAuditLogId: 'missing-audit',
    }),
  );
  await assertFails(
    updateDoc(doc(managerDb, 'occurrences/occurrence-1'), {
      visivel: false,
      moderationStatus: 'ocultada',
      atualizadoEm: now,
      lastAuditLogId: 'missing-visibility-audit',
    }),
  );

  const adminDb = testEnv.authenticatedContext('admin', {role: 'admin'}).firestore();
  const deleteBatch = writeBatch(adminDb);
  deleteBatch.delete(doc(adminDb, 'occurrences/occurrence-1'));
  deleteBatch.set(doc(adminDb, 'auditoria/delete_occurrence_occurrence-1_admin'), {
    acao: 'ocorrencia_apagada_definitivamente',
    alvoTipo: 'occurrence',
    alvoId: 'occurrence-1',
    adminUid: 'admin',
    adminEmail: 'admin@example.test',
    antes: {status: 'registrada'},
    depois: {apagada: true},
    criadoEm: now,
  });
  await assertSucceeds(deleteBatch.commit());
});

test('contagem de apoios não pode ser alterada sem criar o apoio correspondente', async () => {
  const db = testEnv.authenticatedContext('citizen').firestore();
  await assertFails(
    updateDoc(doc(db, 'occurrences/occurrence-1'), {apoiosCount: 1}),
  );
  await assertFails(
    setDoc(doc(db, 'supports/occurrence-1_citizen'), {
      occurrenceId: 'occurrence-1',
      userId: 'citizen',
      criadoEm: now,
    }),
  );
});

test('apoio único atualiza o contador na mesma transação e não pode ser removido', async () => {
  const db = testEnv.authenticatedContext('citizen').firestore();
  const support = doc(db, 'supports/occurrence-1_citizen');
  const data = {
    occurrenceId: 'occurrence-1',
    userId: 'citizen',
    criadoEm: now,
  };

  const occurrenceRef = doc(db, 'occurrences/occurrence-1');
  await assertSucceeds(db.runTransaction(async (transaction) => {
    transaction.set(support, data);
    transaction.update(occurrenceRef, {apoiosCount: 1});
  }));
  await assertFails(db.runTransaction(async (transaction) => {
    transaction.set(support, data);
    transaction.update(occurrenceRef, {apoiosCount: 2});
  }));
  await assertFails(deleteDoc(support));
});

test('dados pessoais e notificações ficam restritos ao dono e à gestão', async () => {
  const citizenDb = testEnv.authenticatedContext('citizen').firestore();
  const managerDb = testEnv.authenticatedContext('manager').firestore();
  const otherDb = testEnv.authenticatedContext('other').firestore();

  await assertSucceeds(getDoc(doc(citizenDb, 'users/citizen')));
  await assertSucceeds(getDoc(doc(managerDb, 'users/citizen')));
  await assertFails(getDoc(doc(otherDb, 'users/citizen')));
  await assertSucceeds(getDoc(doc(citizenDb, 'notifications/notification-1')));
  await assertFails(getDoc(doc(managerDb, 'notifications/notification-1')));
  await assertFails(getDoc(doc(otherDb, 'notifications/notification-1')));
});

test('destinatário só pode marcar a própria notificação como lida', async () => {
  const ownerDb = testEnv.authenticatedContext('citizen').firestore();
  await assertSucceeds(
    updateDoc(doc(ownerDb, 'notifications/notification-1'), {lida: true}),
  );
  await assertFails(
    updateDoc(doc(ownerDb, 'notifications/notification-1'), {mensagem: 'alterada'}),
  );
  const otherDb = testEnv.authenticatedContext('other').firestore();
  await assertFails(
    updateDoc(doc(otherDb, 'notifications/notification-1'), {lida: true}),
  );
});

test('somente gestão cadastra interdição válida', async () => {
  const managerDb = testEnv.authenticatedContext('manager').firestore();
  await assertSucceeds(
    setDoc(doc(managerDb, 'road_blocks/block-2'), {
      titulo: 'Rua fechada',
      descricao: 'Interdição temporária.',
      lat: -22.5643,
      lng: -47.4017,
      periodo: {inicio: now, fim: now},
      status: 'ativa',
      criadoPor: 'manager',
      criadoEm: now,
    }),
  );
  const citizenDb = testEnv.authenticatedContext('citizen').firestore();
  await assertFails(
    setDoc(doc(citizenDb, 'road_blocks/block-3'), {
      titulo: 'Tentativa',
      descricao: '',
      status: 'ativa',
      criadoPor: 'citizen',
      criadoEm: now,
    }),
  );
});

test('usuário não pode se autopromover, mas cria seu perfil citizen', async () => {
  const db = testEnv.authenticatedContext('new-citizen').firestore();
  await assertSucceeds(setDoc(doc(db, 'users/new-citizen'), profile('citizen')));

  const promotionDb = testEnv.authenticatedContext('self-admin').firestore();
  await assertFails(setDoc(doc(promotionDb, 'users/self-admin'), profile('admin')));
});

test('admin altera perfil e papel somente com auditoria atômica', async () => {
  const adminDb = testEnv.authenticatedContext('claim-admin').firestore();
  const batch = writeBatch(adminDb);
  batch.update(doc(adminDb, 'users/citizen'), {
    bloqueado: true,
    lastAdminAuditId: 'audit-user-block',
  });
  batch.set(doc(adminDb, 'auditoria/audit-user-block'), {
    acao: 'usuario_bloqueado',
    alvoTipo: 'user',
    alvoId: 'citizen',
    adminUid: 'claim-admin',
    adminEmail: 'admin@example.test',
    antes: {bloqueado: false},
    depois: {bloqueado: true},
    criadoEm: now,
  });
  await assertSucceeds(batch.commit());

  const roleBatch = writeBatch(adminDb);
  roleBatch.update(doc(adminDb, 'users/citizen'), {
    role: 'admin', lastAdminAuditId: 'audit-user-role',
  });
  roleBatch.set(doc(adminDb, 'auditoria/audit-user-role'), {
    acao: 'usuario_papel_alterado', alvoTipo: 'user', alvoId: 'citizen',
    adminUid: 'claim-admin', adminEmail: 'admin@example.test',
    antes: {role: 'citizen'}, depois: {role: 'admin'}, criadoEm: now,
  });
  await assertSucceeds(roleBatch.commit());
  const citizenDb = testEnv.authenticatedContext('other-citizen').firestore();
  await assertFails(updateDoc(doc(citizenDb, 'users/other-citizen'), {role: 'admin'}));
  await assertFails(updateDoc(doc(citizenDb, 'users/admin'), {role: 'citizen'}));
  const citizenReadDb = testEnv.authenticatedContext('other-citizen').firestore();
  await assertFails(getDoc(doc(citizenReadDb, 'auditoria/audit-user-block')));
  await assertSucceeds(getDoc(doc(adminDb, 'auditoria/audit-user-block')));
  await assertFails(
    updateDoc(doc(adminDb, 'auditoria/audit-user-block'), {
      acao: 'alterada',
    }),
  );
  await assertFails(deleteDoc(doc(adminDb, 'auditoria/audit-user-block')));
});

test('custom claim admin sem role no perfil não concede acesso', async () => {
  const db = testEnv.authenticatedContext('claim-only', {role: 'admin'}).firestore();
  await assertFails(setDoc(doc(db, 'categories/claim-only'), {
    nome: 'Não autorizado', icone: 'block', cor: '#000000', ativa: true,
  }));
});

test('claim admin muda status somente com histórico, justificativa, auditoria e notificação', async () => {
  const db = testEnv.authenticatedContext('claim-admin').firestore();
  const batch = writeBatch(db);
  batch.update(doc(db, 'occurrences/occurrence-1'), {
    status: 'rejeitada',
    statusHistorico: [{
      statusAnterior: 'registrada',
      statusNovo: 'rejeitada',
      justificativa: 'O relato não corresponde aos critérios de publicação.',
      adminUid: 'claim-admin',
      data: now,
    }],
    atualizadoEm: now,
    lastAdminAuditId: 'audit-rejected',
    lastNotificationId: 'notification-rejected',
  });
  batch.set(doc(db, 'auditoria/audit-rejected'), {
    acao: 'status_alterado',
    alvoTipo: 'occurrence',
    alvoId: 'occurrence-1',
    adminUid: 'claim-admin',
    adminEmail: 'admin@example.test',
    antes: {status: 'registrada'},
    depois: {status: 'rejeitada'},
    justificativa: 'O relato não corresponde aos critérios de publicação.',
    criadoEm: now,
  });
  batch.set(doc(db, 'notifications/notification-rejected'), {
    userId: 'citizen',
    occurrenceId: 'occurrence-1',
    mensagem: 'Sua ocorrência mudou para: Rejeitada.',
    lida: false,
    criadoEm: now,
  });
  await assertSucceeds(batch.commit());

  const directBatch = writeBatch(db);
  directBatch.update(doc(db, 'occurrences/occurrence-hidden'), {
    status: 'duplicada',
    atualizadoEm: now,
    lastAdminAuditId: 'audit-without-history',
  });
  directBatch.set(doc(db, 'auditoria/audit-without-history'), {
    acao: 'status_alterado',
    alvoTipo: 'occurrence',
    alvoId: 'occurrence-hidden',
    adminUid: 'claim-admin',
    adminEmail: 'admin@example.test',
    antes: {status: 'registrada'},
    depois: {status: 'duplicada'},
    criadoEm: now,
  });
  await assertFails(directBatch.commit());
});

test('usuário bloqueado não cria ocorrência, apoio ou denúncia', async () => {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await updateDoc(
      doc(context.firestore(), 'users/citizen'),
      {bloqueado: true},
    );
  });
  const db = testEnv.authenticatedContext('citizen').firestore();
  await assertFails(setDoc(doc(db, 'occurrences/blocked-attempt'), occurrence()));
  await assertFails(
    setDoc(doc(db, 'supports/occurrence-1_citizen'), {
      occurrenceId: 'occurrence-1',
      userId: 'citizen',
      criadoEm: now,
    }),
  );
  await assertFails(
    setDoc(doc(db, 'reports/occurrence-1_citizen'), {
      occurrenceId: 'occurrence-1',
      reporterId: 'citizen',
      motivo: 'Esta ocorrência deveria ser revisada pela gestão.',
      status: 'pendente',
      criadoEm: now,
    }),
  );
  await assertFails(
    setDoc(doc(db, 'comments/comment-1'), {userId: 'citizen', text: 'teste'}),
  );
});

test('auditoria é imutável e não pode ser criada fora de uma alteração atômica', async () => {
  const auditLog = {
    actorId: 'manager',
    action: 'status_alterado',
    targetCollection: 'occurrences',
    targetId: 'occurrence-1',
    criadoEm: now,
    before: {
      status: 'registrada',
      visivel: true,
      moderationStatus: 'normal',
    },
    after: {
      status: 'em_analise',
      visivel: true,
      moderationStatus: 'normal',
    },
  };
  const managerDb = testEnv.authenticatedContext('manager').firestore();
  await assertFails(setDoc(doc(managerDb, 'audit_logs/audit-standalone'), auditLog));

  const citizenDb = testEnv.authenticatedContext('citizen').firestore();
  await assertFails(
    setDoc(doc(citizenDb, 'audit_logs/audit-2'), {
      ...auditLog,
      actorId: 'citizen',
    }),
  );

  const atomicBatch = writeBatch(managerDb);
  atomicBatch.update(doc(managerDb, 'occurrences/occurrence-1'), {
    status: 'em_analise',
    atualizadoEm: now,
    lastAuditLogId: 'audit-atomic-1',
    lastNotificationId: 'notification-atomic-1',
  });
  atomicBatch.set(doc(managerDb, 'audit_logs/audit-atomic-1'), auditLog);
  atomicBatch.set(doc(managerDb, 'notifications/notification-atomic-1'), {
    userId: 'citizen',
    occurrenceId: 'occurrence-1',
    mensagem: 'Status atualizado.',
    lida: false,
    criadoEm: now,
  });
  await assertSucceeds(atomicBatch.commit());
  await assertFails(
    updateDoc(doc(managerDb, 'audit_logs/audit-atomic-1'), {action: 'changed'}),
  );
  await assertFails(deleteDoc(doc(managerDb, 'audit_logs/audit-atomic-1')));
});

test('mudança de status não pode reutilizar notificação antiga', async () => {
  const db = testEnv.authenticatedContext('manager').firestore();
  const batch = writeBatch(db);
  batch.update(doc(db, 'occurrences/occurrence-1'), {
    status: 'em_analise',
    atualizadoEm: now,
    lastAuditLogId: 'audit-no-notification',
    lastNotificationId: 'notification-1',
  });
  batch.set(doc(db, 'audit_logs/audit-no-notification'), {
    actorId: 'manager',
    action: 'status_alterado',
    targetCollection: 'occurrences',
    targetId: 'occurrence-1',
    criadoEm: now,
    before: {
      status: 'registrada',
      visivel: true,
      moderationStatus: 'normal',
    },
    after: {
      status: 'em_analise',
      visivel: true,
      moderationStatus: 'normal',
    },
  });
  await assertFails(batch.commit());
});

test('gestor oculta, restaura e classifica com auditoria correspondente', async () => {
  const db = testEnv.authenticatedContext('manager').firestore();

  async function applyAction(occurrenceId, auditId, action, changes) {
    const occurrenceRef = doc(db, `occurrences/${occurrenceId}`);
    const currentSnapshot = await getDoc(occurrenceRef);
    const current = currentSnapshot.data();
    const before = {
      status: current.status,
      visivel: current.visivel,
      moderationStatus: current.moderationStatus ?? 'normal',
    };
    const after = {...before, ...changes};
    const batch = writeBatch(db);
    batch.update(occurrenceRef, {
      ...changes,
      atualizadoEm: now,
      lastAuditLogId: auditId,
    });
    batch.set(doc(db, `audit_logs/${auditId}`), {
      actorId: 'manager',
      action,
      targetCollection: 'occurrences',
      targetId: occurrenceId,
      criadoEm: now,
      before,
      after,
    });
    await assertSucceeds(batch.commit());
  }

  await applyAction('occurrence-1', 'audit-hide', 'ocorrencia_ocultada', {
    visivel: false,
    moderationStatus: 'ocultada',
  });
  await applyAction('occurrence-1', 'audit-restore', 'ocorrencia_restaurada', {
    visivel: true,
    moderationStatus: 'normal',
  });
  await applyAction('occurrence-1', 'audit-spam', 'ocorrencia_spam', {
    visivel: false,
    moderationStatus: 'spam',
  });
  await applyAction('occurrence-1', 'audit-duplicate', 'ocorrencia_duplicidade', {
    visivel: false,
    moderationStatus: 'duplicidade',
  });
});

test('denúncia exige login, ID único e leitura restrita', async () => {
  const citizenDb = testEnv.authenticatedContext('citizen').firestore();
  const reportRef = doc(citizenDb, 'reports/occurrence-1_citizen');
  const report = {
    occurrenceId: 'occurrence-1',
    reporterId: 'citizen',
    motivo: 'Esta ocorrência está duplicada no mesmo local.',
    status: 'pendente',
    criadoEm: now,
  };
  await assertSucceeds(setDoc(reportRef, report));
  await assertFails(setDoc(reportRef, report));

  const managerDb = testEnv.authenticatedContext('manager').firestore();
  await assertSucceeds(getDoc(doc(managerDb, 'reports/occurrence-1_citizen')));
  await assertSucceeds(
    updateDoc(doc(managerDb, 'reports/occurrence-1_citizen'), {
      status: 'analisada',
    }),
  );
  await assertFails(
    updateDoc(doc(managerDb, 'reports/occurrence-1_citizen'), {
      status: 'descartada',
    }),
  );

  const otherDb = testEnv.authenticatedContext('other').firestore();
  await assertFails(getDoc(doc(otherDb, 'reports/occurrence-1_citizen')));
  await assertFails(
    setDoc(doc(otherDb, 'reports/occurrence-1_other'), {
      ...report,
      reporterId: 'citizen',
    }),
  );
  const visitorDb = testEnv.unauthenticatedContext().firestore();
  await assertFails(getDoc(doc(visitorDb, 'reports/occurrence-1_citizen')));
});

test('visitante lê somente o conteúdo público', async () => {
  const db = testEnv.unauthenticatedContext().firestore();
  await assertSucceeds(getDoc(doc(db, 'occurrences/occurrence-1')));
  await assertSucceeds(getDoc(doc(db, 'works/work-1')));
  await assertSucceeds(getDoc(doc(db, 'categories/infraestrutura')));
  await assertSucceeds(getDoc(doc(db, 'statuses/registrada')));
  await assertSucceeds(getDoc(doc(db, 'road_blocks/road-block-1')));
  await assertFails(getDoc(doc(db, 'occurrences/occurrence-hidden')));
  await assertFails(getDoc(doc(db, 'supports/occurrence-1_other')));
  await assertFails(getDoc(doc(db, 'reports/occurrence-1_citizen')));

  // Firestore Rules não filtram os resultados: a própria consulta pública
  // precisa limitar o conjunto aos documentos visíveis.
  const visible = await getDocs(
    query(collection(db, 'occurrences'), where('visivel', '==', true)),
  );
  assert.equal(visible.docs.length, 1);
  assert.equal(visible.docs[0].id, 'occurrence-1');
  await assertFails(getDocs(collection(db, 'occurrences')));
});

test('visitante não grava em coleções públicas', async () => {
  const db = testEnv.unauthenticatedContext().firestore();
  await assertFails(setDoc(doc(db, 'occurrences/visitor-occurrence'), occurrence()));
  await assertFails(setDoc(doc(db, 'works/visitor-work'), {titulo: 'Tentativa'}));
  await assertFails(setDoc(doc(db, 'categories/visitor-category'), {nome: 'Tentativa'}));
  await assertFails(setDoc(doc(db, 'statuses/visitor-status'), {nome: 'Tentativa'}));
  await assertFails(setDoc(doc(db, 'road_blocks/visitor-block'), {titulo: 'Tentativa'}));
  await assertFails(
    setDoc(doc(db, 'supports/occurrence-1_visitor'), {
      occurrenceId: 'occurrence-1',
      userId: 'visitor',
      criadoEm: now,
    }),
  );
});
