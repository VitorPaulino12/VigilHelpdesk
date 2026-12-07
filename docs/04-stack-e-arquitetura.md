# Stack e Arquitetura

## Stack proposta (TG2 / produto)

| Camada | Tecnologia | Por quê |
|---|---|---|
| Back-end | Python 3.12 + FastAPI | Assíncrono, gera documentação de API automaticamente |
| Banco de dados | PostgreSQL 16 + pgvector (HNSW, ≥ 0.8.0) | Dados relacionais e busca vetorial no mesmo banco; evita um banco vetorial separado |
| ORM / migrações | SQLAlchemy 2 + Alembic | O schema ainda muda; Alembic versiona cada alteração |
| Filas / jobs | Redis + RQ + rq-scheduler | Substitui o n8n (removido do escopo) com menos peças que o Celery |
| IA | Gemini (Flash-Lite para triagem, Flash para resposta) + gemini-embedding-2 (768 dim) | Opção mais barata na simulação de custo |
| Orquestração da IA | Código próprio, sem framework | Fluxo fixo (classificar → buscar → responder/escalar); mais fácil de testar e explicar na banca |
| Front-end | Jinja2 + HTMX + Tailwind CSS | Um projeto só, servido pelo próprio FastAPI, sem SPA separada |
| Canal | WhatsApp Cloud API | API oficial da Meta |
| Armazenamento de arquivos | MinIO (dev) / Cloudflare R2 (produção) | Mesma API S3 nos dois ambientes |
| Qualidade | pytest + Ruff | Testes e padronização de código |
| Infra | Docker Compose, VPS + Caddy (HTTPS automático) | Custo fixo baixo, controle total do servidor |
| Observabilidade | Uptime Kuma + Sentry | Monitoramento e erros |
| CI/CD | GitHub + GitHub Actions | Testes a cada push |

Multi-tenant com `id_empresa` em praticamente toda tabela + Row-Level Security no Postgres (RNF003).

## Decisões de arquitetura

- **n8n removido**: toda automação de fluxo (filas, notificações, novas tentativas) passou a viver no backend Python (Redis + RQ), reduzindo custo e superfície de operação.
- **RAG com portas separadas + citação obrigatória**: o LLM dá uma nota de confiança (0–1) e cita os IDs dos trechos usados; sem citação válida, a confiança vira 0. Ver [especificação completa do RAG](03-especificacao-rag.md).
- **SEV1 sempre escala para humano** por padrão (`empresa.sev1_sempre_escala`), mas é configurável por empresa a partir do schema v3.
- **Pacotes de conhecimento por segmento** (RF028) resolvem o "cold start" do MEI: a IA pode responder desde o primeiro dia mesmo sem uma base própria.
- **Orçamento de erro da IA** (estilo SRE): se a taxa de reabertura de chamados resolvidos pela IA passar de 10%/mês, o limiar de confiança da empresa sobe automaticamente até a taxa normalizar.

## Parâmetros do RAG (decididos em 14/10/2026)

| Parâmetro | Valor |
|---|---|
| Tamanho do trecho | 400 tokens |
| Sobreposição | 60 tokens (15%) |
| Trechos recuperados (top-k) | 5 |
| Similaridade mínima (cosseno) | 0,65 (a calibrar) |
| Limiar de confiança | 0,75 por empresa |
| Modelo de embedding | gemini-embedding-2, 768 dimensões |
| Métrica de distância | Cosseno (`vector_cosine_ops`, índice HNSW) |

Detalhes completos de ingestão, recuperação, geração e avaliação em [`03-especificacao-rag.md`](03-especificacao-rag.md).

## Modelo de dados

- [`arquitetura-dados/ER_v3_helpdesk.dbml`](arquitetura-dados/ER_v3_helpdesk.dbml) — 21 tabelas (DBML, abra em [dbdiagram.io](https://dbdiagram.io)).
- [`arquitetura-dados/ER_v4_alteracoes.dbml`](arquitetura-dados/ER_v4_alteracoes.dbml) — alterações do RAG sobre o v3 (`id_pacote`, RLS em `artigo`/`trecho_artigo`, `interacao_ia.similaridade_max`).
- [`arquitetura-dados/schema_postgres.sql`](arquitetura-dados/schema_postgres.sql) — schema físico testado em PostgreSQL real.
- [`arquitetura-dados/migracao_v4_rag.sql`](arquitetura-dados/migracao_v4_rag.sql) — migração v3 → v4.

## Diagramas

- [`diagramas-uml/CasosDeUso_v2.puml`](diagramas-uml/CasosDeUso_v2.puml) — casos de uso (PlantUML).
- [`diagramas-uml/FluxoRaias_v2.puml`](diagramas-uml/FluxoRaias_v2.puml) — fluxo em raias (swimlane) do atendimento, da abertura à resolução ou escalonamento.

Renderize os `.puml` em [plantuml.com](https://plantuml.com) ou com a extensão PlantUML do VS Code.
