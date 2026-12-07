-- Helpdesk com IA - schema PostgreSQL 16 + pgvector (gerado a partir de helpdesk_er.dbml)
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TYPE "perfil_usuario" AS ENUM (
  'cliente',
  'tecnico',
  'administrador'
);

CREATE TYPE "canal" AS ENUM (
  'portal',
  'whatsapp',
  'email'
);

CREATE TYPE "status_chamado" AS ENUM (
  'aberto',
  'em_triagem',
  'aguardando_cliente',
  'encaminhado',
  'em_atendimento',
  'resolvido',
  'encerrado',
  'reaberto',
  'cancelado'
);

CREATE TYPE "severidade" AS ENUM (
  'sev1',
  'sev2',
  'sev3',
  'sev4'
);

CREATE TYPE "tipo_autor" AS ENUM (
  'cliente',
  'tecnico',
  'administrador',
  'ia',
  'sistema'
);

CREATE TYPE "etapa_ia" AS ENUM (
  'categorizar',
  'classificar_severidade',
  'consultar_rag',
  'sugerir_solucao',
  'gerar_resumo'
);

CREATE TYPE "status_envio" AS ENUM (
  'pendente',
  'enviado',
  'falhou'
);

CREATE TYPE "status_artigo" AS ENUM (
  'rascunho',
  'publicado',
  'arquivado'
);

CREATE TABLE "plano" (
  "id_plano" serial PRIMARY KEY,
  "nome" varchar(50) UNIQUE NOT NULL,
  "preco_mensal" numeric(10,2) NOT NULL,
  "limite_chamados_mes" int NOT NULL,
  "limite_usuarios" int NOT NULL,
  "ativo" boolean NOT NULL DEFAULT true
);

CREATE TABLE "empresa" (
  "id_empresa" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "id_plano" int NOT NULL,
  "razao_social" varchar(150) NOT NULL,
  "documento" varchar(18) UNIQUE,
  "segmento" varchar(60),
  "whatsapp_phone_id" varchar(40) UNIQUE,
  "limiar_confianca_ia" numeric(3,2) NOT NULL DEFAULT 0.75,
  "status_assinatura" varchar(20) NOT NULL DEFAULT 'trial',
  "criado_em" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "uso_mensal" (
  "id_empresa" uuid,
  "competencia" date,
  "chamados_abertos" int NOT NULL DEFAULT 0,
  "chamados_resolvidos_ia" int NOT NULL DEFAULT 0,
  "tokens_entrada" bigint NOT NULL DEFAULT 0,
  "tokens_saida" bigint NOT NULL DEFAULT 0,
  "custo_ia_usd" numeric(10,4) NOT NULL DEFAULT 0,
  PRIMARY KEY ("id_empresa", "competencia")
);

CREATE TABLE "usuario" (
  "id_usuario" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "id_empresa" uuid NOT NULL,
  "nome" varchar(120) NOT NULL,
  "email" varchar(150),
  "telefone" varchar(20),
  "senha_hash" varchar(255),
  "perfil" perfil_usuario NOT NULL DEFAULT 'cliente',
  "ativo" boolean NOT NULL DEFAULT true,
  "consentimento_lgpd_em" timestamptz,
  "criado_em" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "categoria" (
  "id_categoria" serial PRIMARY KEY,
  "id_empresa" uuid NOT NULL,
  "nome" varchar(60) NOT NULL,
  "descricao" text
);

CREATE TABLE "politica_sla" (
  "id_empresa" uuid,
  "severidade" severidade,
  "tempo_resposta_min" int NOT NULL,
  "tempo_resolucao_min" int NOT NULL,
  PRIMARY KEY ("id_empresa", "severidade")
);

CREATE TABLE "chamado" (
  "id_chamado" bigserial PRIMARY KEY,
  "id_empresa" uuid NOT NULL,
  "protocolo" varchar(20) UNIQUE NOT NULL,
  "id_cliente" uuid NOT NULL,
  "id_tecnico" uuid,
  "id_categoria" int,
  "titulo" varchar(150),
  "descricao" text NOT NULL,
  "canal_origem" canal NOT NULL DEFAULT 'portal',
  "status" status_chamado NOT NULL DEFAULT 'aberto',
  "severidade" severidade,
  "resolvido_por_ia" boolean NOT NULL DEFAULT false,
  "confianca_ia" numeric(3,2),
  "resumo_ia" text,
  "solucao_sugerida" text,
  "qtd_reaberturas" smallint NOT NULL DEFAULT 0,
  "sla_resposta_ate" timestamptz,
  "sla_resolucao_ate" timestamptz,
  "data_abertura" timestamptz NOT NULL DEFAULT (now()),
  "data_primeira_resposta" timestamptz,
  "data_resolucao" timestamptz,
  "data_encerramento" timestamptz,
  "atualizado_em" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "mensagem_chamado" (
  "id_mensagem" bigserial PRIMARY KEY,
  "id_chamado" bigint NOT NULL,
  "tipo_autor" tipo_autor NOT NULL,
  "id_autor" uuid,
  "canal" canal NOT NULL,
  "conteudo" text NOT NULL,
  "id_externo" varchar(100) UNIQUE,
  "criado_em" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "historico_chamado" (
  "id_historico" bigserial PRIMARY KEY,
  "id_chamado" bigint NOT NULL,
  "tipo_autor" tipo_autor NOT NULL,
  "id_autor" uuid,
  "acao" varchar(60) NOT NULL,
  "status_anterior" status_chamado,
  "status_novo" status_chamado,
  "detalhes" jsonb,
  "data_hora" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "anexo" (
  "id_anexo" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "id_chamado" bigint NOT NULL,
  "id_mensagem" bigint,
  "nome_arquivo" varchar(255) NOT NULL,
  "mime_type" varchar(100) NOT NULL,
  "tamanho_bytes" int NOT NULL,
  "caminho_storage" varchar(500) NOT NULL,
  "hash_sha256" char(64) NOT NULL,
  "contem_dado_pessoal" boolean NOT NULL DEFAULT false,
  "criado_em" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "avaliacao" (
  "id_avaliacao" serial PRIMARY KEY,
  "id_chamado" bigint UNIQUE NOT NULL,
  "nota" smallint NOT NULL,
  "problema_resolvido" boolean,
  "comentario" text,
  "criado_em" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "notificacao" (
  "id_notificacao" bigserial PRIMARY KEY,
  "id_usuario" uuid NOT NULL,
  "id_chamado" bigint,
  "canal" canal NOT NULL,
  "mensagem" text NOT NULL,
  "status_envio" status_envio NOT NULL DEFAULT 'pendente',
  "tentativas" smallint NOT NULL DEFAULT 0,
  "erro" text,
  "lida" boolean NOT NULL DEFAULT false,
  "criado_em" timestamptz NOT NULL DEFAULT (now()),
  "enviada_em" timestamptz
);

CREATE TABLE "pacote_conhecimento" (
  "id_pacote" serial PRIMARY KEY,
  "nome" varchar(100) NOT NULL,
  "segmento" varchar(60) NOT NULL,
  "versao" varchar(20) NOT NULL,
  "descricao" text
);

CREATE TABLE "empresa_pacote" (
  "id_empresa" uuid,
  "id_pacote" int,
  "ativado_em" timestamptz NOT NULL DEFAULT (now()),
  PRIMARY KEY ("id_empresa", "id_pacote")
);

CREATE TABLE "artigo" (
  "id_artigo" bigserial PRIMARY KEY,
  "id_empresa" uuid,
  "id_pacote" int,
  "id_autor" uuid,
  "titulo" varchar(200) NOT NULL,
  "conteudo" text NOT NULL,
  "origem" varchar(20) NOT NULL DEFAULT 'manual',
  "status" status_artigo NOT NULL DEFAULT 'rascunho',
  "criado_em" timestamptz NOT NULL DEFAULT (now()),
  "atualizado_em" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "trecho_artigo" (
  "id_trecho" bigserial PRIMARY KEY,
  "id_artigo" bigint NOT NULL,
  "id_empresa" uuid,
  "ordem" int NOT NULL,
  "conteudo" text NOT NULL,
  "qtd_tokens" int,
  "embedding" vector(768) NOT NULL,
  "modelo_embedding" varchar(60) NOT NULL,
  "criado_em" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "interacao_ia" (
  "id_interacao" bigserial PRIMARY KEY,
  "id_chamado" bigint NOT NULL,
  "etapa" etapa_ia NOT NULL,
  "modelo" varchar(60) NOT NULL,
  "tokens_entrada" int,
  "tokens_saida" int,
  "custo_usd" numeric(10,6),
  "confianca" numeric(3,2),
  "latencia_ms" int,
  "sucesso" boolean NOT NULL,
  "erro" text,
  "trechos_usados" bigint[],
  "criado_em" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "log_auditoria" (
  "id_log" bigserial PRIMARY KEY,
  "id_empresa" uuid,
  "id_usuario" uuid,
  "acao" varchar(60) NOT NULL,
  "entidade" varchar(60),
  "id_entidade" varchar(60),
  "ip" inet,
  "detalhes" jsonb,
  "criado_em" timestamptz NOT NULL DEFAULT (now())
);

CREATE UNIQUE INDEX ON "usuario" ("id_empresa", "email");

CREATE UNIQUE INDEX ON "usuario" ("id_empresa", "telefone");

CREATE UNIQUE INDEX ON "categoria" ("id_empresa", "nome");

CREATE INDEX ON "chamado" ("id_empresa", "status");

CREATE INDEX ON "chamado" ("id_empresa", "data_abertura");

CREATE INDEX ON "chamado" ("id_tecnico");

CREATE UNIQUE INDEX ON "trecho_artigo" ("id_artigo", "ordem");

COMMENT ON COLUMN "plano"."nome" IS 'Ex.: Essencial, Pro';

COMMENT ON COLUMN "plano"."limite_chamados_mes" IS 'Teto de chamados incluídos no plano';

COMMENT ON COLUMN "empresa"."documento" IS 'CNPJ ou CPF (MEI)';

COMMENT ON COLUMN "empresa"."segmento" IS 'Ex.: loja virtual, clínica, prestador de serviço';

COMMENT ON COLUMN "empresa"."whatsapp_phone_id" IS 'phone_number_id da WhatsApp Cloud API';

COMMENT ON COLUMN "empresa"."limiar_confianca_ia" IS 'Abaixo disso a IA escala para técnico (RNF de confiança)';

COMMENT ON COLUMN "empresa"."status_assinatura" IS 'trial | ativa | inadimplente | cancelada';

COMMENT ON TABLE "uso_mensal" IS 'Consolidado para cobrança, limite do plano e indicadores (RF de relatórios). Atualizado por job agendado.';

COMMENT ON COLUMN "uso_mensal"."competencia" IS 'Primeiro dia do mês';

COMMENT ON TABLE "usuario" IS 'CHECK (email IS NOT NULL OR telefone IS NOT NULL). Técnico e administrador exigem email e senha_hash.';

COMMENT ON COLUMN "usuario"."telefone" IS 'Formato E.164 (+5511999999999). Identifica quem chega pelo WhatsApp';

COMMENT ON COLUMN "usuario"."senha_hash" IS 'Argon2/bcrypt. Nulo para cliente que só usa WhatsApp';

COMMENT ON COLUMN "usuario"."consentimento_lgpd_em" IS 'Quando aceitou os termos/política de privacidade';

COMMENT ON TABLE "politica_sla" IS 'Metas de atendimento por severidade (SLO interno no espírito de SRE).';

COMMENT ON COLUMN "politica_sla"."tempo_resposta_min" IS 'Prazo para a primeira resposta';

COMMENT ON COLUMN "chamado"."protocolo" IS 'Ex.: 2026-000123, exibido ao cliente';

COMMENT ON COLUMN "chamado"."id_tecnico" IS 'Nulo enquanto a IA atende';

COMMENT ON COLUMN "chamado"."confianca_ia" IS '0 a 1. Comparado com empresa.limiar_confianca_ia';

COMMENT ON COLUMN "chamado"."resumo_ia" IS 'Resumo para o técnico';

COMMENT ON TABLE "mensagem_chamado" IS 'Conversa do chamado. Mensagens fragmentadas do WhatsApp são agrupadas por janela de tempo antes de irem para a IA.';

COMMENT ON COLUMN "mensagem_chamado"."id_autor" IS 'Nulo quando o autor é a IA ou o sistema';

COMMENT ON COLUMN "mensagem_chamado"."id_externo" IS 'wamid do WhatsApp: evita processar o mesmo webhook duas vezes';

COMMENT ON COLUMN "historico_chamado"."acao" IS 'Ex.: status_alterado, encaminhado, reaberto';

COMMENT ON COLUMN "anexo"."caminho_storage" IS 'Chave no object storage; nunca o arquivo no banco';

COMMENT ON COLUMN "anexo"."contem_dado_pessoal" IS 'LGPD: restringe acesso e define retenção';

COMMENT ON COLUMN "avaliacao"."nota" IS 'CHECK (nota BETWEEN 1 AND 5)';

COMMENT ON COLUMN "notificacao"."tentativas" IS 'Retry com backoff (substitui o que o n8n fazia)';

COMMENT ON TABLE "pacote_conhecimento" IS 'Pacotes prontos por segmento, mantidos pela plataforma (global, sem id_empresa).';

COMMENT ON COLUMN "pacote_conhecimento"."segmento" IS 'Ex.: loja virtual, clínica';

COMMENT ON TABLE "artigo" IS 'CHECK (id_empresa IS NOT NULL OR id_pacote IS NOT NULL)';

COMMENT ON COLUMN "artigo"."id_empresa" IS 'Nulo = artigo de pacote global';

COMMENT ON COLUMN "artigo"."origem" IS 'manual | upload | pacote | chamado_resolvido';

COMMENT ON COLUMN "trecho_artigo"."id_empresa" IS 'Copiado do artigo para filtrar a busca por tenant';

COMMENT ON COLUMN "trecho_artigo"."conteudo" IS 'Chunk de ~300-500 tokens';

COMMENT ON COLUMN "trecho_artigo"."embedding" IS 'pgvector. Índice HNSW com distância de cosseno';

COMMENT ON TABLE "interacao_ia" IS 'Explica cada decisão da IA e mede custo real por chamado.';

COMMENT ON COLUMN "interacao_ia"."erro" IS 'Timeout, indisponibilidade etc. (fallback de IA indisponível)';

COMMENT ON COLUMN "interacao_ia"."trechos_usados" IS 'ids de trecho_artigo usados no contexto (rastreabilidade da resposta)';

COMMENT ON TABLE "log_auditoria" IS 'Somente inserção (append-only).';

COMMENT ON COLUMN "log_auditoria"."acao" IS 'login, login_falhou, usuario_alterado, artigo_publicado, exportacao_dados...';

ALTER TABLE "empresa" ADD FOREIGN KEY ("id_plano") REFERENCES "plano" ("id_plano") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "uso_mensal" ADD FOREIGN KEY ("id_empresa") REFERENCES "empresa" ("id_empresa") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "usuario" ADD FOREIGN KEY ("id_empresa") REFERENCES "empresa" ("id_empresa") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "categoria" ADD FOREIGN KEY ("id_empresa") REFERENCES "empresa" ("id_empresa") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "politica_sla" ADD FOREIGN KEY ("id_empresa") REFERENCES "empresa" ("id_empresa") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "chamado" ADD FOREIGN KEY ("id_empresa") REFERENCES "empresa" ("id_empresa") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "chamado" ADD FOREIGN KEY ("id_cliente") REFERENCES "usuario" ("id_usuario") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "chamado" ADD FOREIGN KEY ("id_tecnico") REFERENCES "usuario" ("id_usuario") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "chamado" ADD FOREIGN KEY ("id_categoria") REFERENCES "categoria" ("id_categoria") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "mensagem_chamado" ADD FOREIGN KEY ("id_chamado") REFERENCES "chamado" ("id_chamado") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "mensagem_chamado" ADD FOREIGN KEY ("id_autor") REFERENCES "usuario" ("id_usuario") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "historico_chamado" ADD FOREIGN KEY ("id_chamado") REFERENCES "chamado" ("id_chamado") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "historico_chamado" ADD FOREIGN KEY ("id_autor") REFERENCES "usuario" ("id_usuario") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "anexo" ADD FOREIGN KEY ("id_chamado") REFERENCES "chamado" ("id_chamado") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "anexo" ADD FOREIGN KEY ("id_mensagem") REFERENCES "mensagem_chamado" ("id_mensagem") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "avaliacao" ADD FOREIGN KEY ("id_chamado") REFERENCES "chamado" ("id_chamado") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "notificacao" ADD FOREIGN KEY ("id_usuario") REFERENCES "usuario" ("id_usuario") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "notificacao" ADD FOREIGN KEY ("id_chamado") REFERENCES "chamado" ("id_chamado") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "empresa_pacote" ADD FOREIGN KEY ("id_empresa") REFERENCES "empresa" ("id_empresa") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "empresa_pacote" ADD FOREIGN KEY ("id_pacote") REFERENCES "pacote_conhecimento" ("id_pacote") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "artigo" ADD FOREIGN KEY ("id_empresa") REFERENCES "empresa" ("id_empresa") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "artigo" ADD FOREIGN KEY ("id_pacote") REFERENCES "pacote_conhecimento" ("id_pacote") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "artigo" ADD FOREIGN KEY ("id_autor") REFERENCES "usuario" ("id_usuario") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "trecho_artigo" ADD FOREIGN KEY ("id_artigo") REFERENCES "artigo" ("id_artigo") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "trecho_artigo" ADD FOREIGN KEY ("id_empresa") REFERENCES "empresa" ("id_empresa") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "interacao_ia" ADD FOREIGN KEY ("id_chamado") REFERENCES "chamado" ("id_chamado") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "log_auditoria" ADD FOREIGN KEY ("id_empresa") REFERENCES "empresa" ("id_empresa") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "log_auditoria" ADD FOREIGN KEY ("id_usuario") REFERENCES "usuario" ("id_usuario") DEFERRABLE INITIALLY IMMEDIATE;

-- ---------------------------------------------------------------
-- Regras que o DBML não expressa
-- ---------------------------------------------------------------
ALTER TABLE "usuario" ADD CONSTRAINT ck_usuario_contato
  CHECK (email IS NOT NULL OR telefone IS NOT NULL);
ALTER TABLE "usuario" ADD CONSTRAINT ck_usuario_staff_login
  CHECK (perfil = 'cliente' OR (email IS NOT NULL AND senha_hash IS NOT NULL));
ALTER TABLE "avaliacao" ADD CONSTRAINT ck_avaliacao_nota CHECK (nota BETWEEN 1 AND 5);
ALTER TABLE "artigo" ADD CONSTRAINT ck_artigo_dono
  CHECK (id_empresa IS NOT NULL OR id_pacote IS NOT NULL);
ALTER TABLE "chamado" ADD CONSTRAINT ck_chamado_confianca CHECK (confianca_ia BETWEEN 0 AND 1);
ALTER TABLE "empresa" ADD CONSTRAINT ck_empresa_limiar CHECK (limiar_confianca_ia BETWEEN 0 AND 1);

-- Busca semântica do RAG (cosseno)
CREATE INDEX ix_trecho_embedding ON "trecho_artigo" USING hnsw (embedding vector_cosine_ops);
CREATE INDEX ix_trecho_empresa ON "trecho_artigo" (id_empresa);

-- Isolamento entre empresas (Row-Level Security) - exemplo na tabela chamado.
-- A aplicação executa: SET app.id_empresa = '<uuid>' no início de cada requisição.
ALTER TABLE "chamado" ENABLE ROW LEVEL SECURITY;
CREATE POLICY p_chamado_tenant ON "chamado"
  USING (id_empresa = current_setting('app.id_empresa')::uuid);

-- Consulta RAG de referência (top 5 trechos da empresa + pacotes ativos):
-- SELECT t.id_trecho, t.conteudo, 1 - (t.embedding <=> :query_embedding) AS similaridade
-- FROM trecho_artigo t JOIN artigo a USING (id_artigo)
-- WHERE a.status = 'publicado'
--   AND (t.id_empresa = :id_empresa
--        OR a.id_pacote IN (SELECT id_pacote FROM empresa_pacote WHERE id_empresa = :id_empresa))
-- ORDER BY t.embedding <=> :query_embedding
-- LIMIT 5;
