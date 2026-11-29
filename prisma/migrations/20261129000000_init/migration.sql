-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "Papel" AS ENUM ('CREDOR', 'DEVEDOR');

-- CreateEnum
CREATE TYPE "CanalConvite" AS ENUM ('EMAIL', 'WHATSAPP', 'LINK');

-- CreateEnum
CREATE TYPE "TipoOperacao" AS ENUM ('EMPRESTIMO', 'VENDA');

-- CreateEnum
CREATE TYPE "SistemaAmortizacao" AS ENUM ('PRICE', 'JUROS_SIMPLES');

-- CreateEnum
CREATE TYPE "ModoAssinatura" AS ENUM ('DIGITAL', 'FISICA_CARTORIO');

-- CreateEnum
CREATE TYPE "StatusOperacao" AS ENUM ('RASCUNHO', 'AGUARDANDO_ASSINATURA', 'EM_ANALISE_CONTRATO', 'ATIVA', 'AGUARDANDO_QUITACAO', 'QUITADA', 'RENEGOCIADA', 'CANCELADA');

-- CreateEnum
CREATE TYPE "StatusParcela" AS ENUM ('PENDENTE', 'AGUARDANDO_CONFERENCIA', 'PARCIALMENTE_PAGA', 'PAGA', 'CANCELADA');

-- CreateEnum
CREATE TYPE "MetodoPagamento" AS ENUM ('PIX', 'DINHEIRO', 'TRANSFERENCIA', 'OUTROS');

-- CreateEnum
CREATE TYPE "OrigemPagamento" AS ENUM ('BAIXA_MANUAL', 'COMPROVANTE_DEVEDOR', 'ANTECIPACAO');

-- CreateEnum
CREATE TYPE "StatusConferencia" AS ENUM ('AGUARDANDO_CONFERENCIA', 'CONFIRMADO', 'REJEITADO');

-- CreateEnum
CREATE TYPE "StatusAntecipacao" AS ENUM ('SOLICITADA', 'CONFIRMADA', 'REJEITADA', 'CANCELADA');

-- CreateEnum
CREATE TYPE "TipoDocumento" AS ENUM ('CONTRATO_GERADO', 'CONTRATO_ASSINADO', 'TERMO_QUITACAO', 'COMPROVANTE_PAGAMENTO');

-- CreateEnum
CREATE TYPE "StatusAnaliseDocumento" AS ENUM ('NAO_APLICAVEL', 'AGUARDANDO_ANALISE', 'APROVADO', 'REJEITADO');

-- CreateEnum
CREATE TYPE "TipoMovimentacaoEstoque" AS ENUM ('ENTRADA', 'SAIDA_VENDA', 'ESTORNO_CANCELAMENTO', 'AJUSTE');

-- CreateEnum
CREATE TYPE "StatusSincronizacaoAgenda" AS ENUM ('NAO_SINCRONIZADO', 'PENDENTE', 'SINCRONIZADO', 'REMOVIDO', 'ERRO');

-- CreateTable
CREATE TABLE "usuarios" (
    "id" TEXT NOT NULL,
    "nome" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "senhaHash" TEXT,
    "papel" "Papel" NOT NULL,
    "ativo" BOOLEAN NOT NULL DEFAULT true,
    "ultimoLoginEm" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "usuarios_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "contas_oauth" (
    "id" TEXT NOT NULL,
    "usuarioId" TEXT NOT NULL,
    "provedor" TEXT NOT NULL,
    "provedorContaId" TEXT NOT NULL,
    "email" TEXT,
    "escopos" TEXT,
    "refreshTokenCifrado" TEXT,
    "accessTokenCifrado" TEXT,
    "accessTokenExpiraEm" TIMESTAMP(3),
    "calendarId" TEXT NOT NULL DEFAULT 'primary',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "contas_oauth_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "devedores" (
    "id" TEXT NOT NULL,
    "credorId" TEXT NOT NULL,
    "usuarioId" TEXT,
    "nomeCompleto" TEXT NOT NULL,
    "cpf" CHAR(11),
    "rg" TEXT,
    "nacionalidade" TEXT,
    "estadoCivil" TEXT,
    "profissao" TEXT,
    "email" TEXT,
    "telefone" TEXT,
    "cep" CHAR(8),
    "logradouro" TEXT,
    "numero" TEXT,
    "complemento" TEXT,
    "bairro" TEXT,
    "cidade" TEXT,
    "uf" CHAR(2),
    "observacoes" TEXT,
    "ativo" BOOLEAN NOT NULL DEFAULT true,
    "inativadoEm" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "devedores_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "convites" (
    "id" TEXT NOT NULL,
    "devedorId" TEXT NOT NULL,
    "criadoPorId" TEXT NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "canal" "CanalConvite" NOT NULL,
    "expiraEm" TIMESTAMP(3) NOT NULL,
    "usadoEm" TIMESTAMP(3),
    "revogadoEm" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "convites_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "produtos" (
    "id" TEXT NOT NULL,
    "credorId" TEXT NOT NULL,
    "nome" TEXT NOT NULL,
    "descricao" TEXT,
    "numeroSerie" TEXT,
    "quantidadeEstoque" INTEGER NOT NULL DEFAULT 0,
    "valorCusto" DECIMAL(10,2) NOT NULL,
    "valorVenda" DECIMAL(10,2) NOT NULL,
    "ativo" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "produtos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "movimentacoes_estoque" (
    "id" TEXT NOT NULL,
    "produtoId" TEXT NOT NULL,
    "operacaoId" TEXT,
    "registradoPorId" TEXT NOT NULL,
    "tipo" "TipoMovimentacaoEstoque" NOT NULL,
    "quantidade" INTEGER NOT NULL,
    "observacao" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "movimentacoes_estoque_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "operacoes" (
    "id" TEXT NOT NULL,
    "numero" SERIAL NOT NULL,
    "credorId" TEXT NOT NULL,
    "devedorId" TEXT NOT NULL,
    "tipo" "TipoOperacao" NOT NULL,
    "status" "StatusOperacao" NOT NULL DEFAULT 'RASCUNHO',
    "sistemaAmortizacao" "SistemaAmortizacao" NOT NULL DEFAULT 'PRICE',
    "modoAssinatura" "ModoAssinatura" NOT NULL DEFAULT 'DIGITAL',
    "descricao" TEXT,
    "valorPrincipal" DECIMAL(10,2) NOT NULL,
    "taxaJurosMensal" DECIMAL(7,6) NOT NULL,
    "multaAtrasoPercentual" DECIMAL(7,6) NOT NULL DEFAULT 0,
    "jurosMoraDiario" DECIMAL(7,6) NOT NULL DEFAULT 0,
    "quantidadeParcelas" INTEGER NOT NULL,
    "dataPrimeiroVencimento" DATE NOT NULL,
    "operacaoOrigemId" TEXT,
    "ativadaEm" TIMESTAMP(3),
    "quitadaEm" TIMESTAMP(3),
    "canceladaEm" TIMESTAMP(3),
    "motivoCancelamento" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "operacoes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "itens_operacao" (
    "id" TEXT NOT NULL,
    "operacaoId" TEXT NOT NULL,
    "produtoId" TEXT NOT NULL,
    "quantidade" INTEGER NOT NULL,
    "valorUnitario" DECIMAL(10,2) NOT NULL,
    "valorCustoUnitario" DECIMAL(10,2) NOT NULL,
    "numeroSerie" TEXT,

    CONSTRAINT "itens_operacao_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "parcelas" (
    "id" TEXT NOT NULL,
    "operacaoId" TEXT NOT NULL,
    "numero" INTEGER NOT NULL,
    "dataVencimento" DATE NOT NULL,
    "valorPrincipal" DECIMAL(10,2) NOT NULL,
    "valorJuros" DECIMAL(10,2) NOT NULL,
    "valorOriginal" DECIMAL(10,2) NOT NULL,
    "status" "StatusParcela" NOT NULL DEFAULT 'PENDENTE',
    "pagaEm" TIMESTAMP(3),
    "googleEventId" TEXT,
    "statusAgenda" "StatusSincronizacaoAgenda" NOT NULL DEFAULT 'NAO_SINCRONIZADO',
    "agendaSincronizadaEm" TIMESTAMP(3),
    "agendaErro" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "parcelas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "testemunhas" (
    "id" TEXT NOT NULL,
    "operacaoId" TEXT NOT NULL,
    "nomeCompleto" TEXT NOT NULL,
    "cpf" CHAR(11) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "testemunhas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "registros_cartorio" (
    "id" TEXT NOT NULL,
    "operacaoId" TEXT NOT NULL,
    "nomeCartorio" TEXT NOT NULL,
    "comarca" TEXT,
    "numeroRegistro" TEXT NOT NULL,
    "livro" TEXT,
    "folha" TEXT,
    "dataRegistro" DATE NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "registros_cartorio_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "documentos" (
    "id" TEXT NOT NULL,
    "operacaoId" TEXT NOT NULL,
    "pagamentoId" TEXT,
    "antecipacaoId" TEXT,
    "enviadoPorId" TEXT NOT NULL,
    "tipo" "TipoDocumento" NOT NULL,
    "nomeArquivo" TEXT NOT NULL,
    "storageKey" TEXT NOT NULL,
    "mimeType" TEXT NOT NULL,
    "tamanhoBytes" INTEGER NOT NULL,
    "hashSha256" CHAR(64),
    "statusAnalise" "StatusAnaliseDocumento" NOT NULL DEFAULT 'NAO_APLICAVEL',
    "motivoRejeicao" TEXT,
    "analisadoEm" TIMESTAMP(3),
    "analisadoPorId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "documentos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pagamentos" (
    "id" TEXT NOT NULL,
    "parcelaId" TEXT NOT NULL,
    "antecipacaoId" TEXT,
    "origem" "OrigemPagamento" NOT NULL,
    "metodoPagamento" "MetodoPagamento" NOT NULL,
    "statusConferencia" "StatusConferencia" NOT NULL,
    "valorPago" DECIMAL(10,2) NOT NULL,
    "valorMulta" DECIMAL(10,2) NOT NULL DEFAULT 0,
    "valorJurosMora" DECIMAL(10,2) NOT NULL DEFAULT 0,
    "valorDesconto" DECIMAL(10,2) NOT NULL DEFAULT 0,
    "valorAmortizado" DECIMAL(10,2) NOT NULL,
    "dataPagamento" TIMESTAMP(3) NOT NULL,
    "observacao" TEXT,
    "registradoPorId" TEXT NOT NULL,
    "conferidoPorId" TEXT,
    "conferidoEm" TIMESTAMP(3),
    "motivoRejeicao" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "pagamentos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "antecipacoes" (
    "id" TEXT NOT NULL,
    "operacaoId" TEXT NOT NULL,
    "solicitadaPorId" TEXT NOT NULL,
    "conferidaPorId" TEXT,
    "status" "StatusAntecipacao" NOT NULL DEFAULT 'SOLICITADA',
    "dataReferencia" DATE NOT NULL,
    "valorBruto" DECIMAL(10,2) NOT NULL,
    "valorDesconto" DECIMAL(10,2) NOT NULL,
    "valorLiquido" DECIMAL(10,2) NOT NULL,
    "conferidaEm" TIMESTAMP(3),
    "motivoRejeicao" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "antecipacoes_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "usuarios_email_key" ON "usuarios"("email");

-- CreateIndex
CREATE UNIQUE INDEX "contas_oauth_provedor_provedorContaId_key" ON "contas_oauth"("provedor", "provedorContaId");

-- CreateIndex
CREATE UNIQUE INDEX "contas_oauth_usuarioId_provedor_key" ON "contas_oauth"("usuarioId", "provedor");

-- CreateIndex
CREATE UNIQUE INDEX "devedores_usuarioId_key" ON "devedores"("usuarioId");

-- CreateIndex
CREATE INDEX "devedores_credorId_ativo_nomeCompleto_idx" ON "devedores"("credorId", "ativo", "nomeCompleto");

-- CreateIndex
CREATE UNIQUE INDEX "devedores_credorId_cpf_key" ON "devedores"("credorId", "cpf");

-- CreateIndex
CREATE UNIQUE INDEX "convites_tokenHash_key" ON "convites"("tokenHash");

-- CreateIndex
CREATE INDEX "convites_devedorId_idx" ON "convites"("devedorId");

-- CreateIndex
CREATE INDEX "produtos_credorId_ativo_nome_idx" ON "produtos"("credorId", "ativo", "nome");

-- CreateIndex
CREATE INDEX "movimentacoes_estoque_produtoId_createdAt_idx" ON "movimentacoes_estoque"("produtoId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "operacoes_numero_key" ON "operacoes"("numero");

-- CreateIndex
CREATE INDEX "operacoes_credorId_status_idx" ON "operacoes"("credorId", "status");

-- CreateIndex
CREATE INDEX "operacoes_devedorId_status_idx" ON "operacoes"("devedorId", "status");

-- CreateIndex
CREATE INDEX "itens_operacao_operacaoId_idx" ON "itens_operacao"("operacaoId");

-- CreateIndex
CREATE INDEX "parcelas_status_dataVencimento_idx" ON "parcelas"("status", "dataVencimento");

-- CreateIndex
CREATE INDEX "parcelas_statusAgenda_idx" ON "parcelas"("statusAgenda");

-- CreateIndex
CREATE UNIQUE INDEX "parcelas_operacaoId_numero_key" ON "parcelas"("operacaoId", "numero");

-- CreateIndex
CREATE INDEX "testemunhas_operacaoId_idx" ON "testemunhas"("operacaoId");

-- CreateIndex
CREATE UNIQUE INDEX "registros_cartorio_operacaoId_key" ON "registros_cartorio"("operacaoId");

-- CreateIndex
CREATE UNIQUE INDEX "documentos_storageKey_key" ON "documentos"("storageKey");

-- CreateIndex
CREATE INDEX "documentos_operacaoId_tipo_idx" ON "documentos"("operacaoId", "tipo");

-- CreateIndex
CREATE INDEX "documentos_pagamentoId_idx" ON "documentos"("pagamentoId");

-- CreateIndex
CREATE INDEX "documentos_antecipacaoId_idx" ON "documentos"("antecipacaoId");

-- CreateIndex
CREATE INDEX "pagamentos_parcelaId_statusConferencia_idx" ON "pagamentos"("parcelaId", "statusConferencia");

-- CreateIndex
CREATE INDEX "pagamentos_dataPagamento_metodoPagamento_idx" ON "pagamentos"("dataPagamento", "metodoPagamento");

-- CreateIndex
CREATE INDEX "antecipacoes_operacaoId_status_idx" ON "antecipacoes"("operacaoId", "status");

-- AddForeignKey
ALTER TABLE "contas_oauth" ADD CONSTRAINT "contas_oauth_usuarioId_fkey" FOREIGN KEY ("usuarioId") REFERENCES "usuarios"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "devedores" ADD CONSTRAINT "devedores_credorId_fkey" FOREIGN KEY ("credorId") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "devedores" ADD CONSTRAINT "devedores_usuarioId_fkey" FOREIGN KEY ("usuarioId") REFERENCES "usuarios"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "convites" ADD CONSTRAINT "convites_devedorId_fkey" FOREIGN KEY ("devedorId") REFERENCES "devedores"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "convites" ADD CONSTRAINT "convites_criadoPorId_fkey" FOREIGN KEY ("criadoPorId") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "produtos" ADD CONSTRAINT "produtos_credorId_fkey" FOREIGN KEY ("credorId") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "movimentacoes_estoque" ADD CONSTRAINT "movimentacoes_estoque_produtoId_fkey" FOREIGN KEY ("produtoId") REFERENCES "produtos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "movimentacoes_estoque" ADD CONSTRAINT "movimentacoes_estoque_operacaoId_fkey" FOREIGN KEY ("operacaoId") REFERENCES "operacoes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "movimentacoes_estoque" ADD CONSTRAINT "movimentacoes_estoque_registradoPorId_fkey" FOREIGN KEY ("registradoPorId") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "operacoes" ADD CONSTRAINT "operacoes_credorId_fkey" FOREIGN KEY ("credorId") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "operacoes" ADD CONSTRAINT "operacoes_devedorId_fkey" FOREIGN KEY ("devedorId") REFERENCES "devedores"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "operacoes" ADD CONSTRAINT "operacoes_operacaoOrigemId_fkey" FOREIGN KEY ("operacaoOrigemId") REFERENCES "operacoes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "itens_operacao" ADD CONSTRAINT "itens_operacao_operacaoId_fkey" FOREIGN KEY ("operacaoId") REFERENCES "operacoes"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "itens_operacao" ADD CONSTRAINT "itens_operacao_produtoId_fkey" FOREIGN KEY ("produtoId") REFERENCES "produtos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "parcelas" ADD CONSTRAINT "parcelas_operacaoId_fkey" FOREIGN KEY ("operacaoId") REFERENCES "operacoes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "testemunhas" ADD CONSTRAINT "testemunhas_operacaoId_fkey" FOREIGN KEY ("operacaoId") REFERENCES "operacoes"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "registros_cartorio" ADD CONSTRAINT "registros_cartorio_operacaoId_fkey" FOREIGN KEY ("operacaoId") REFERENCES "operacoes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documentos" ADD CONSTRAINT "documentos_operacaoId_fkey" FOREIGN KEY ("operacaoId") REFERENCES "operacoes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documentos" ADD CONSTRAINT "documentos_pagamentoId_fkey" FOREIGN KEY ("pagamentoId") REFERENCES "pagamentos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documentos" ADD CONSTRAINT "documentos_antecipacaoId_fkey" FOREIGN KEY ("antecipacaoId") REFERENCES "antecipacoes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documentos" ADD CONSTRAINT "documentos_enviadoPorId_fkey" FOREIGN KEY ("enviadoPorId") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documentos" ADD CONSTRAINT "documentos_analisadoPorId_fkey" FOREIGN KEY ("analisadoPorId") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pagamentos" ADD CONSTRAINT "pagamentos_parcelaId_fkey" FOREIGN KEY ("parcelaId") REFERENCES "parcelas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pagamentos" ADD CONSTRAINT "pagamentos_antecipacaoId_fkey" FOREIGN KEY ("antecipacaoId") REFERENCES "antecipacoes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pagamentos" ADD CONSTRAINT "pagamentos_registradoPorId_fkey" FOREIGN KEY ("registradoPorId") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pagamentos" ADD CONSTRAINT "pagamentos_conferidoPorId_fkey" FOREIGN KEY ("conferidoPorId") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "antecipacoes" ADD CONSTRAINT "antecipacoes_operacaoId_fkey" FOREIGN KEY ("operacaoId") REFERENCES "operacoes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "antecipacoes" ADD CONSTRAINT "antecipacoes_solicitadaPorId_fkey" FOREIGN KEY ("solicitadaPorId") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "antecipacoes" ADD CONSTRAINT "antecipacoes_conferidaPorId_fkey" FOREIGN KEY ("conferidaPorId") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;


-- =============================================================================
-- Restrições adicionais (copiado de prisma/sql/restricoes.sql)
-- =============================================================================
-- =============================================================================
-- Restrições de integridade que o schema.prisma não consegue expressar.
--
-- Como usar (uma única vez, na migration inicial):
--   1. npx prisma migrate dev --create-only --name init
--   2. Cole o conteúdo deste arquivo no FINAL de
--      prisma/migrations/<timestamp>_init/migration.sql
--   3. npx prisma migrate dev
--
-- Por que no banco e não só na aplicação? Porque o banco é a última linha de
-- defesa: um bug, um script manual ou uma rota esquecida não conseguem gravar
-- dinheiro inconsistente.
-- =============================================================================

-- ---------- Formatos ----------
ALTER TABLE "devedores"
  ADD CONSTRAINT "devedores_cpf_formato" CHECK ("cpf" IS NULL OR "cpf" ~ '^[0-9]{11}$'),
  ADD CONSTRAINT "devedores_cep_formato" CHECK ("cep" IS NULL OR "cep" ~ '^[0-9]{8}$'),
  ADD CONSTRAINT "devedores_uf_formato"  CHECK ("uf"  IS NULL OR "uf"  ~ '^[A-Z]{2}$');

ALTER TABLE "testemunhas"
  ADD CONSTRAINT "testemunhas_cpf_formato" CHECK ("cpf" ~ '^[0-9]{11}$');

-- ---------- Estoque (RF07–RF08) ----------
ALTER TABLE "produtos"
  ADD CONSTRAINT "produtos_estoque_nao_negativo" CHECK ("quantidadeEstoque" >= 0),
  ADD CONSTRAINT "produtos_valores_nao_negativos" CHECK ("valorCusto" >= 0 AND "valorVenda" >= 0);

ALTER TABLE "itens_operacao"
  ADD CONSTRAINT "itens_quantidade_positiva" CHECK ("quantidade" > 0),
  ADD CONSTRAINT "itens_valores_nao_negativos" CHECK ("valorUnitario" >= 0 AND "valorCustoUnitario" >= 0);

ALTER TABLE "movimentacoes_estoque"
  ADD CONSTRAINT "movimentacoes_quantidade_nao_zero" CHECK ("quantidade" <> 0);

-- ---------- Operação (RF09) ----------
ALTER TABLE "operacoes"
  ADD CONSTRAINT "operacoes_principal_positivo" CHECK ("valorPrincipal" > 0),
  ADD CONSTRAINT "operacoes_parcelas_minimo"    CHECK ("quantidadeParcelas" >= 1),
  ADD CONSTRAINT "operacoes_taxas_nao_negativas" CHECK (
    "taxaJurosMensal" >= 0 AND "multaAtrasoPercentual" >= 0 AND "jurosMoraDiario" >= 0
  ),
  ADD CONSTRAINT "operacoes_nao_renegocia_a_si_mesma" CHECK (
    "operacaoOrigemId" IS NULL OR "operacaoOrigemId" <> "id"
  );

-- ---------- Parcela (RF10): valor original = principal + juros ----------
ALTER TABLE "parcelas"
  ADD CONSTRAINT "parcelas_numero_positivo" CHECK ("numero" >= 1),
  ADD CONSTRAINT "parcelas_valores_nao_negativos" CHECK ("valorPrincipal" >= 0 AND "valorJuros" >= 0),
  ADD CONSTRAINT "parcelas_soma_original" CHECK ("valorOriginal" = "valorPrincipal" + "valorJuros");

-- ---------- Pagamento (RF20–RF22): identidade contábil ----------
ALTER TABLE "pagamentos"
  ADD CONSTRAINT "pagamentos_valor_pago_positivo" CHECK ("valorPago" > 0),
  ADD CONSTRAINT "pagamentos_componentes_nao_negativos" CHECK (
    "valorMulta" >= 0 AND "valorJurosMora" >= 0 AND "valorDesconto" >= 0 AND "valorAmortizado" >= 0
  ),
  ADD CONSTRAINT "pagamentos_identidade_contabil" CHECK (
    "valorAmortizado" = "valorPago" - "valorMulta" - "valorJurosMora" + "valorDesconto"
  ),
  ADD CONSTRAINT "pagamentos_rejeicao_tem_motivo" CHECK (
    "statusConferencia" <> 'REJEITADO' OR "motivoRejeicao" IS NOT NULL
  );

-- ---------- Antecipação (RF27) ----------
ALTER TABLE "antecipacoes"
  ADD CONSTRAINT "antecipacoes_valores_nao_negativos" CHECK (
    "valorBruto" >= 0 AND "valorDesconto" >= 0 AND "valorLiquido" >= 0
  ),
  ADD CONSTRAINT "antecipacoes_liquido" CHECK ("valorLiquido" = "valorBruto" - "valorDesconto");

-- ---------- Documento ----------
ALTER TABLE "documentos"
  ADD CONSTRAINT "documentos_tamanho_positivo" CHECK ("tamanhoBytes" > 0),
  ADD CONSTRAINT "documentos_rejeicao_tem_motivo" CHECK (
    "statusAnalise" <> 'REJEITADO' OR "motivoRejeicao" IS NOT NULL
  );

-- ---------- RF15: modo físico só é válido com registro em cartório ----------
-- A regra envolve DUAS tabelas, então um CHECK não basta: usamos uma
-- CONSTRAINT TRIGGER "DEFERRABLE INITIALLY DEFERRED". Ela só é verificada no
-- COMMIT, o que permite, dentro da mesma transação, criar a operação já ativa
-- e em seguida inserir o registro de cartório (que depende do id da operação).
CREATE OR REPLACE FUNCTION "fn_exige_registro_cartorio"() RETURNS trigger AS $$
BEGIN
  IF NEW."modoAssinatura" = 'FISICA_CARTORIO'
     AND NEW."status" IN ('ATIVA', 'AGUARDANDO_QUITACAO', 'QUITADA')
     AND NOT EXISTS (
       SELECT 1 FROM "registros_cartorio" r WHERE r."operacaoId" = NEW."id"
     )
  THEN
    RAISE EXCEPTION 'Operação % em modo FISICA_CARTORIO exige registro em cartório (RF15)', NEW."numero"
      USING ERRCODE = 'check_violation';
  END IF;
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER "trg_operacoes_exige_registro_cartorio"
  AFTER INSERT OR UPDATE OF "status", "modoAssinatura" ON "operacoes"
  DEFERRABLE INITIALLY DEFERRED
  FOR EACH ROW EXECUTE FUNCTION "fn_exige_registro_cartorio"();
