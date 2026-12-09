# Organização Financeira — GitHub Pages + Supabase

Esta versão usa Supabase Auth para cadastro/login e banco de dados Supabase com sincronização em tempo real. Cada conta possui dados financeiros privados; usuários diferentes não acessam os dados uns dos outros.

## Configuração necessária
1. Crie um projeto em https://supabase.com/.
2. Abra **SQL Editor**, cole `supabase-schema.sql` e execute.
3. Em **Project Settings > API**, copie Project URL e chave pública `anon`.
4. Preencha esses valores em `supabase-config.js`.
5. Em **Authentication > URL Configuration**, configure a URL do GitHub Pages como Site URL e Redirect URL, por exemplo `https://SEU_USUARIO.github.io/SEU_REPOSITORIO/`.
6. Envie `index.html`, `supabase-config.js` e `supabase-schema.sql` para a raiz do repositório. Ative GitHub Pages em Settings > Pages.

## Segurança e limites
- A tabela tem RLS: cada usuário só pode ler/inserir/alterar a linha cujo user_id corresponde ao seu próprio auth.uid().
- Use somente a chave pública anon no navegador. Nunca publique service_role, senha do banco ou segredos.
- A confirmação de e-mail pode estar ativa conforme as configurações de Authentication.
- O painel administrativo antigo foi desativado porque dependia de um backend proprietário. Bloqueios de contas e cobrança recorrente Mercado Pago exigem backend seguro adicional; não devem ser implementados com segredos no HTML.
- O HTML mantém cache local como apoio. O banco Supabase é a fonte central de sincronização.
