#!/usr/bin/env node

/*
 * Migração deliberadamente explícita e não destrutiva do contrato legado.
 * Requer credenciais administrativas fora do repositório (ADC ou
 * GOOGLE_APPLICATION_CREDENTIALS). Sem --execute, apenas relata o que faria.
 */
const admin = require('firebase-admin');

const execute = process.argv.includes('--execute');
const projectIndex = process.argv.indexOf('--project');
const projectId = projectIndex >= 0 ? process.argv[projectIndex + 1] : undefined;

if (projectIndex >= 0 && !projectId) {
  throw new Error('Informe um ID após --project.');
}

admin.initializeApp(projectId ? {projectId} : undefined);
const db = admin.firestore();

const categoryMap = {
  acessibilidade: 'acessibilidade',
  infraestrutura: 'infraestrutura',
  riscos: 'seguranca_risco',
  iluminacao: 'infraestrutura',
  transporte: 'infraestrutura',
  outros: 'infraestrutura',
};

const statusMap = {
  aberta: 'registrada',
  pendente: 'registrada',
  andamento: 'em_andamento',
  em_andamento: 'em_andamento',
  resolvida: 'resolvida',
  concluida: 'resolvida',
};

const roleMap = {
  cidadao: 'citizen',
  citizen: 'citizen',
  gestor: 'manager',
  manager: 'manager',
  administrador: 'admin',
  admin: 'admin',
};

function normalize(value) {
  return String(value || '')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .trim();
}

function timestampOrNow(value) {
  return value instanceof admin.firestore.Timestamp
    ? value
    : admin.firestore.Timestamp.now();
}

async function migrateUsers() {
  const snapshot = await db.collection('users').get();
  let migrated = 0;

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const role = roleMap[normalize(data.role || data.tipo)] || 'citizen';
    const target = {
      nome: String(data.nome || '').trim(),
      email: String(data.email || '').trim(),
      role,
      criadoEm: timestampOrNow(data.criadoEm),
    };

    if (!target.nome || !target.email) {
      console.warn(`users/${doc.id}: ignorado (nome ou email ausente).`);
      continue;
    }

    migrated += 1;
    if (execute) await db.collection('users').doc(doc.id).set(target);
  }
  return migrated;
}

async function migrateOccurrences() {
  const snapshot = await db.collection('ocorrencias').get();
  let migrated = 0;

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const categoryId = categoryMap[normalize(data.categoria)];
    const userId = String(data.usuarioId || '').trim();
    const descricao = String(data.descricao || '').trim();
    const bairro = String(data.bairro || '').trim();
    const lat = Number(data.latitude);
    const lng = Number(data.longitude);

    if (!categoryId || !userId || !descricao || !bairro || !Number.isFinite(lat) || !Number.isFinite(lng)) {
      console.warn(
        `ocorrencias/${doc.id}: ignorado. É necessário categoria mapeável, usuarioId, descricao, bairro, latitude e longitude.`,
      );
      continue;
    }

    const target = {
      userId,
      categoryId,
      descricao,
      lat,
      lng,
      bairro,
      status: statusMap[normalize(data.status)] || 'registrada',
      visivel: true,
      criadoEm: timestampOrNow(data.criadoEm),
      atualizadoEm: timestampOrNow(data.atualizadoEm || data.criadoEm),
    };

    if (typeof data.photoUrl === 'string' && data.photoUrl.trim()) {
      target.photoUrl = data.photoUrl.trim();
    }

    migrated += 1;
    if (execute) await db.collection('occurrences').doc(doc.id).set(target);
  }
  return migrated;
}

async function migrateWorks() {
  const snapshot = await db.collection('obras').get();
  let migrated = 0;

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const lat = Number(data.latitude);
    const lng = Number(data.longitude);
    const titulo = String(data.titulo || data.nome || '').trim();

    if (!titulo || !Number.isFinite(lat) || !Number.isFinite(lng)) {
      console.warn(`obras/${doc.id}: ignorado (titulo, latitude ou longitude ausente).`);
      continue;
    }

    const target = {
      titulo,
      descricao: String(data.descricao || '').trim(),
      endereco: String(data.endereco || '').trim(),
      lat,
      lng,
      status: String(data.status || 'planejada').trim(),
      criadoPor: String(data.criadoPor || '').trim(),
      criadoEm: timestampOrNow(data.criadoEm),
    };

    if (data.previsao instanceof admin.firestore.Timestamp) {
      target.periodo = {fim: data.previsao};
    }

    migrated += 1;
    if (execute) await db.collection('works').doc(doc.id).set(target);
  }
  return migrated;
}

async function main() {
  console.log(execute ? 'Executando migração.' : 'Simulação: nada será gravado.');
  const users = await migrateUsers();
  const occurrences = await migrateOccurrences();
  const works = await migrateWorks();
  console.log(`Prontos: users=${users}, occurrences=${occurrences}, works=${works}.`);
  if (!execute) console.log('Revise os avisos e repita com --execute para gravar.');
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
