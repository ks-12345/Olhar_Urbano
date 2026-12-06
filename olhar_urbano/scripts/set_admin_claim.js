#!/usr/bin/env node

const {applicationDefault, initializeApp} = require('firebase-admin/app');
const {getAuth} = require('firebase-admin/auth');

const email = process.argv[2]?.trim();
if (!email) {
  throw new Error('Uso: node scripts/set_admin_claim.js <email>');
}

const app = initializeApp({
  credential: applicationDefault(),
  projectId: process.env.GCLOUD_PROJECT || 'olharurbano-e9203',
});

async function setAdminClaim() {
  const auth = getAuth(app);
  const user = await auth.getUserByEmail(email);
  await auth.setCustomUserClaims(user.uid, {
    ...user.customClaims,
    role: 'admin',
  });
  console.log(`Claim role=admin definido para ${email} (${user.uid}).`);
  console.log('Peça ao usuário que encerre e inicie a sessão novamente.');
}

setAdminClaim();
