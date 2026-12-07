-- Helpdesk com IA - migração do schema v3 para v4 (suporte ao RAG)
-- Base: "Especificação do RAG - Helpdesk com IA" (14/10/2026).
-- Requer PostgreSQL 16 e pgvector >= 0.8.0 (varredura iterativa no HNSW).
-- Aplicar depois de schema_postgres_v3.sql. No TG2, vira uma revisão do Alembic.

BEGIN;

-- 1. Pacote no trecho: permite filtrar "empresa OU pacotes ativos" sem JOIN com artigo
ALTER TABLE trecho_artigo
  ADD COLUMN id_pacote int REFERENCES pacote_conhecimento (id_pacote);

UPDATE trecho_artigo t
   SET id_pacote = a.id_pacote
  FROM artigo a
 WHERE a.id_artigo = t.id_artigo
   AND t.id_pacote IS NULL;

ALTER TABLE trecho_artigo
  ADD CONSTRAINT ck_trecho_dono CHECK (id_empresa IS NOT NULL OR id_pacote IS NOT NULL);

CREATE INDEX ix_trecho_pacote ON trecho_artigo (id_pacote);

COMMENT ON COLUMN trecho_artigo.id_pacote IS 'Copiado do artigo; preenchido só em trechos de pacote global';
COMMENT ON COLUMN trecho_artigo.conteudo IS 'Trecho de 400 tokens com 60 de sobreposição';

-- 2. Row-Level Security em artigo e trecho_artigo.
--    Leitura: linhas da empresa da sessão + linhas de pacote (id_empresa nulo).
--    Quais pacotes valem para a empresa é decidido pela consulta (empresa_pacote).
--    Escrita: só linhas da própria empresa. Pacotes globais são carregados
--    pelo papel dono das tabelas, que não passa pelo RLS.
ALTER TABLE artigo ENABLE ROW LEVEL SECURITY;

CREATE POLICY p_artigo_leitura ON artigo FOR SELECT
  USING (id_empresa = current_setting('app.id_empresa')::uuid OR id_empresa IS NULL);

CREATE POLICY p_artigo_escrita ON artigo FOR ALL
  USING (id_empresa = current_setting('app.id_empresa')::uuid)
  WITH CHECK (id_empresa = current_setting('app.id_empresa')::uuid);

ALTER TABLE trecho_artigo ENABLE ROW LEVEL SECURITY;

CREATE POLICY p_trecho_leitura ON trecho_artigo FOR SELECT
  USING (id_empresa = current_setting('app.id_empresa')::uuid OR id_empresa IS NULL);

CREATE POLICY p_trecho_escrita ON trecho_artigo FOR ALL
  USING (id_empresa = current_setting('app.id_empresa')::uuid)
  WITH CHECK (id_empresa = current_setting('app.id_empresa')::uuid);

-- 3. Maior similaridade encontrada em cada busca, para calibrar o mínimo de 0,65
ALTER TABLE interacao_ia
  ADD COLUMN similaridade_max numeric(4,3);

ALTER TABLE interacao_ia
  ADD CONSTRAINT ck_interacao_similaridade CHECK (similaridade_max BETWEEN -1 AND 1);

COMMENT ON COLUMN interacao_ia.similaridade_max IS 'Maior similaridade de cosseno da etapa consultar_rag';

COMMIT;
