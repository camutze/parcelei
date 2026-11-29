# Decisões de arquitetura — Parcelei

Registro curto das decisões já tomadas, com o motivo de cada uma. Uma decisão só muda com uma nova entrada aqui.

| # | Decisão | Motivo |
|---|---------|--------|
| 1 | Dev local: Next.js + PostgreSQL em Docker. Produção (spec v3.0): Cloudflare + Neon/Hyperdrive + R2. Wrangler/OpenNext entram só na etapa de deploy. | Depurar localmente é mais simples. O Prisma com driver adapter (`@prisma/adapter-pg`) funciona nos dois ambientes. |
| 2 | Prisma 7 (`prisma-client`, URL em `prisma.config.ts`). | Versão atual; driver adapters prontos para o edge. |
| 3 | Nomenclatura do CLAUDE.md prevalece sobre o PDF: `VENDA`, `OUTROS`, `Decimal(10,2)`. | O CLAUDE.md é a regra do projeto; consistência acima de tudo. |
| 4 | `Usuario` (login) separado de `Devedor` (cliente). `Devedor.usuarioId` é opcional. | Modo híbrido: há clientes que nunca acessam o sistema. |
| 5 | Auth.js v5 com sessão JWT e **sem** o adapter Prisma. Tokens do Google ficam em `ContaOAuth`, com o refresh token cifrado em AES-256-GCM. | O login por senha (Credentials) exige JWT; assim também mantemos os nomes das tabelas em português. |
| 6 | Status derivados (`ATRASADA`, `INADIMPLENTE`, multa, mora, saldo) **não** são gravados. | Um valor gravado ficaria desatualizado com a simples passagem do tempo. |
| 7 | Vencimentos em `@db.Date`. | Evita deslocamento de fuso (vencimento do dia 10 aparecendo como dia 9). |
| 8 | `Pagamento` não é editado nem apagado; o registro errado é rejeitado. Identidade: `valorAmortizado = valorPago − multa − mora + desconto`. | Rastreabilidade de pagamentos (Regra nº 4). |
| 9 | Restrições que o Prisma não expressa ficam em `prisma/sql/restricoes.sql`, aplicado na migration inicial. | O banco é a última linha de defesa. |
| 10 | Entrada (sinal) em vendas **não** entra agora. | Fora dos RFs; adicionar depois é uma migration simples. |
| 11 | Relações opcionais com `onDelete: Restrict` (exceto `Devedor.usuario`, que usa `SetNull`). | O padrão do Prisma (`SET NULL`) desligaria pagamentos e trilhas de auditoria sem aviso. |
| 12 | Prisma fixado em 7.10.1 (`--save-exact`). | O tag `latest` do npm apontava para uma RC da v8. CLI e client precisam da mesma versão. |
| 13 | Acesso só por convite: login com Google só é aceito se já existir `Usuario` ativo com o mesmo e-mail verificado. | Sistema financeiro privado; não há cadastro aberto. |
| 14 | Login com Google pede só `openid email profile`. O escopo do Calendar será pedido à parte, só para o Credor (Sprint 5). | Menor privilégio: o devedor não precisa conceder acesso à agenda. |
| 15 | Autorização em duas camadas: Proxy (checagem otimista pelo JWT) + DAL em `src/lib/dal.ts` (confere `ativo`/papel/`devedorId` no banco a cada request). | O JWT vale 7 dias; inativar um usuário precisa ter efeito imediato. |
| 16 | Senha com bcrypt custo 12; e-mail inexistente também executa um bcrypt. | Impede descobrir quais e-mails têm conta pelo tempo de resposta. |
| 17 | `cacheComponents` mantido (padrão do Next 16): toda leitura de sessão fica atrás de `<Suspense>`. | Seguir o modelo atual do framework; o build acusa violações. |
