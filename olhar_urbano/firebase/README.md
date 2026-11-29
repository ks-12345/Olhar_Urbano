# Firestore: publicação e perfis elevados

As regras e os índices versionados são a cópia oficial. A leitura pública é limitada a `occurrences` com `visivel: true`, `works`, `categories`, `statuses` e `road_blocks`; coleções pessoais e apoios não têm leitura pública. Para publicar no projeto correto, após instalar o Firebase CLI e autenticar em uma conta proprietária, execute na raiz deste app:

```powershell
npx firebase-tools deploy --only firestore --project SEU_PROJECT_ID
```

O app cria apenas documentos `users/{uid}` com `role: citizen`. Para criar o primeiro `admin` ou um `manager`, use o Firebase Console conforme o guia consolidado:

1. Em Authentication, crie a conta por e-mail/senha e copie o UID.
2. Em Firestore, crie `users/{UID}` com `nome`, `email`, `role` (`admin` ou `manager`) e `criadoEm` (timestamp).
3. Nunca altere um papel pelo cliente ou publique regras abertas para contornar `permission-denied`.

Gestores e administradores podem criar registros imutáveis em `audit_logs`; mudanças relevantes no futuro painel devem criar esse registro no mesmo fluxo de ação. A publicação no Console e a criação desses perfis são ações manuais porque este ambiente não tem acesso ao projeto Firebase.
