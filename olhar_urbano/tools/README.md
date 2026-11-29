# Migração Firestore

O script `migrate_firestore.js` copia dados legados sem apagar as coleções antigas. Ele usa credenciais administrativas e nunca deve receber uma chave ou conta de serviço versionada no repositório.

Pré-requisitos locais:

1. Node.js 20 ou superior.
2. Dependência `firebase-admin` instalada fora da versão do app Flutter: `npm install --no-save firebase-admin`.
3. Credencial de serviço indicada em `GOOGLE_APPLICATION_CREDENTIALS` ou Application Default Credentials autorizadas no projeto Firebase.

Primeiro execute somente a simulação e corrija os documentos que o script listar como ignorados:

```powershell
node tools/migrate_firestore.js --project SEU_PROJECT_ID
```

Após backup no Console Firebase e revisão da simulação, execute a cópia:

```powershell
node tools/migrate_firestore.js --project SEU_PROJECT_ID --execute
```

Os documentos legados só são migrados quando possuem todos os dados obrigatórios do novo contrato. Em especial, ocorrências antigas sem `bairro` são listadas e devem ser completadas manualmente antes de uma nova execução. O script mapeia `aberta` para `registrada`, `andamento` para `em_andamento` e `resolvida` para `resolvida`, além de gravar `visivel: true` nos documentos migrados. O script não remove `ocorrencias` nem `obras`; a remoção, se desejada, é uma ação manual posterior ao aceite da migração.
