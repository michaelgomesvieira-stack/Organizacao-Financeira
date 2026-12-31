# Organização Financeira

Aplicativo web responsivo publicado na Vercel, com autenticação Supabase Auth e dados privados sincronizados no Supabase (região São Paulo).

## Operação

- O banco em produção é a fonte central dos dados. A sincronização também tenta atualizar periodicamente quando o canal Realtime fica indisponível.
- A função de alertas é executada diariamente às 08h no horário de Fortaleza, com novas tentativas às 08h10 e às 08h30 para entregas ainda pendentes.
- O aplicativo usa apenas a chave pública do Supabase. Nunca publique chaves secretas, senha do banco ou dados de clientes neste repositório.
- O esquema SQL histórico do repositório não representa todas as migrações aplicadas ao projeto em produção. Não o execute sobre o banco ativo. Para recuperação da infraestrutura, mantenha exportação e instruções de restauração atualizadas fora deste repositório.

## Backup manual protegido

1. Entre na sua conta e sincronize todas as alterações.
2. Abra **Histórico e lixeira > Baixar backup**.
3. Defina uma senha exclusiva de pelo menos 12 caracteres e confirme.
4. Guarde o arquivo JSON criptografado fora do dispositivo, em armazenamento privado. Guarde a senha separadamente; o aplicativo não pode recuperá-la.
5. Para consultar ou restaurar, abra **Histórico e lixeira > Importar**, selecione o arquivo e digite a senha. Confira o conteúdo antes de restaurar lançamentos e saldo inicial.

O arquivo inclui uma cópia da carteira de investimentos para conferência e recuperação manual, sem substituir automaticamente a carteira existente. Backups antigos dos lançamentos continuam compatíveis. O backup é individual: não inclui contas de autenticação, credenciais, segredos do servidor, sessões ou a configuração do banco inteiro.

No plano gratuito, o backup completo do banco deve ser exportado manualmente pelo administrador e guardado de forma privada e criptografada, fora do Supabase. Consulte [Database Backups](https://supabase.com/docs/guides/platform/backups) para o procedimento oficial. Não armazene dumps de produção no repositório.

## Segurança

A autorização é controlada no banco por RLS e por funções com permissões restritas. As rotas públicas não devem usar credenciais privilegiadas. As novas senhas exigem pelo menos 12 caracteres no formulário de cadastro. O código do cliente usa versão fixa da biblioteca Supabase.
