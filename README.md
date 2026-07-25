# Documento de Especificação Técnica: Sistema Parcelei

## 1. Visão Geral do Projeto
**Objetivo:** Aplicação web para gestão de crédito, empréstimos e venda parcelada de hardware, com foco no controle de caixa, integração de agenda e automação de cobranças.

## 2. Pilha de Tecnologias (Tech Stack)
* **Front-end:** Next.js (React) com TailwindCSS (foco em responsividade mobile e integração simplificada via NextAuth.js).
* **Back-end:** Node.js com Fastify (ou Express) e Prisma ORM (foco em tipagem forte com TypeScript e facilidade de manipulação de dados).
* **Banco de Dados:** PostgreSQL (padrão ouro para transações financeiras ACID; uso do tipo Decimal para valores monetários).

---

## 3. Requisitos Funcionais (RF)

### Módulo 1: Autenticação e Gestão de Acessos
* **RF01 - Níveis de Acesso:** O sistema deve permitir o login com distinção clara de permissões e visibilidade entre Credor (Administrador) e Devedor (Cliente). Suporte a credenciais nativas ou autenticação OAuth 2.0 (Google).

### Módulo 2: Gestão de Clientes (Painel do Credor)
* **RF02 - Cadastro Manual de Clientes:** O Credor deve ser capaz de criar, editar e inativar perfis de Devedores internamente.
* **RF03 - Onboarding Digital:** O sistema deve gerar um link de convite (para e-mail ou WhatsApp) para que o cliente preencha seus dados cadastrais e crie sua senha.
* **RF04 - Listagem Geral de Clientes:** A tela principal deve listar clientes ativos, exibindo Nome, Status (Adimplente/Inadimplente) e saldo total devedor em aberto.
* **RF05 - Busca e Filtros:** A listagem deve conter campo de busca por nome e filtros rápidos (ex: apenas inadimplentes ou aguardando assinatura).
* **RF06 - Ficha Detalhada (Drill-down):** Tela dedicada ao cliente com dados de contato e histórico completo de operações ativas e encerradas.

### Módulo 3: Gestão de Estoque (Para Vendas de Hardware)
* **RF07 - Catálogo de Produtos:** Interface para o cadastro de peças (ex: Placa de Vídeo, Processador), armazenando Nome, Quantidade em Estoque e Valor de Custo.
* **RF08 - Baixa Automática de Estoque:** Ao registrar uma nova venda vinculada a um produto, o sistema deve abater automaticamente a quantidade do estoque.

### Módulo 4: Gestão de Operações (Empréstimos e Vendas)
* **RF09 - Registro de Operação:** O Credor deve poder lançar uma operação (Empréstimo ou Venda), definindo valor principal, taxas/juros, quantidade de parcelas e data do primeiro vencimento.
* **RF10 - Motor de Parcelamento Automático:** Com base no RF09, o sistema deve projetar e gerar no banco de dados o cronograma futuro de parcelas.

### Módulo 5: Gestão de Contratos e Documentos
* **RF11 - Geração Automática de Contrato:** Após confirmação da operação, compilar um PDF detalhando partes, valores, cronograma e cláusulas.
* **RF12 - Fluxo de Assinatura Digital:** Notificar o Devedor para realizar download, assinatura junto a uma testemunha e posterior upload.
* **RF13 - Aprovação de Contrato:** O Credor deve poder visualizar o contrato submetido pelo Devedor e aprová-lo ou rejeitá-lo.
* **RF14 - Upload Manual de Contratos:** Opção para o Credor anexar contrato escaneado/fotografado, ativando a operação sem interação digital do cliente.
* **RF15 - Bypass de Assinatura (Modo Físico):** Permitir criar operações com Assinatura Física (válido somente com registro em cartório), isentando o onboarding digital.
* **RF16 - Termo de Quitação (Upload):** Ao liquidar a última parcela, habilitar espaço para o Credor fazer upload do Termo de Quitação assinado.
* **RF17 - Acesso à Quitação (Devedor):** Documento de quitação deve ficar disponível para download no painel do Devedor, encerrando a operação.

### Módulo 6: Gestão Financeira e Conciliação
* **RF18 - Dashboard Financeiro:** Indicadores chave: Recebíveis do Mês, Índice de Inadimplência (destaque) e Capital Ativo na rua.
* **RF19 - Controle de Inadimplência:** Sinalizar visualmente parcelas em atraso e calcular multas/juros moratórios automaticamente.
* **RF20 - Baixa Manual de Parcelas:** Credor pode registrar pagamento (total/parcial) de forma autônoma.
* **RF21 - Identificação da Forma de Pagamento:** Obrigatório registrar o método (PIX, Dinheiro em espécie, Transferência) ao dar baixa.
* **RF22 - Anexação Manual de Comprovantes:** Permitir anexar comprovante externo (ex: print do WhatsApp) na baixa manual.
* **RF23 - Relatórios de Caixa:** Filtragem e extração de relatórios cruzando data com a forma de pagamento.

### Módulo 7: Painel do Devedor (Visão do Cliente)
* **RF24 - Dashboard do Cliente:** Painel simplificado com total da dívida, data/valor da próxima parcela e histórico de pagamentos.
* **RF25 - Repositório de Contrato:** Área para visualizar e fazer upload do contrato assinado inicialmente.
* **RF26 - Central de Comprovantes:** Upload de comprovante de pagamento diretamente na parcela, alterando status para Aguardando Conferência.
* **RF27 - Antecipação de Parcelas (Amortização):** Seleção de parcelas futuras para pagamento, com cálculo automático de abatimento de juros.

### Módulo 8: Integração e Agendamento (Google Calendar)
* **RF28 - Sincronização com Google Agenda (Credor):** Integração via API criando eventos automáticos para cada parcela gerada, visando controle de fluxo de caixa.
* **RF29 - Eventos de Cobrança (Devedor):** Disparo de convites de calendário para a agenda do Devedor, criando lembretes padronizados de vencimento.
* **RF30 - Atualização Dinâmica:** Em caso de antecipação, renegociação ou baixa, atualizar/excluir automaticamente o evento no Google Agenda.
