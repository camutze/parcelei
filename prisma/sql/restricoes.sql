-- =============================================================================
-- Restrições de integridade que o schema.prisma não consegue expressar.
--
-- Já está incluído no final de prisma/migrations/20261129000000_init/migration.sql.
-- Este arquivo é a fonte legível. Ao criar uma nova restrição, gere uma migration
-- com `npx prisma migrate dev --create-only --name <nome>` e escreva o SQL nela.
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
