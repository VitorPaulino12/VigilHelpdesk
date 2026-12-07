# Vigil — Helpdesk com IA

**Automação de atendimento Tier 1 para micro e pequenas empresas brasileiras**, com triagem e respostas por IA (RAG), SLA por severidade seguindo práticas de SRE, e entrada pelo portal web e pelo **WhatsApp**.

> Trabalho de Graduação (TG1/TG2) — Fatec Cruzeiro, curso de Análise e Desenvolvimento de Sistemas.
> Autores: Vitor Augusto Jardim Paulino, Fabiano José de Oliveira Neto, Giovanni Romanelli Pires · Orientador: Prof. Warner Brezolin

**⚠️ Todos os direitos reservados.** Repositório publicado só para demonstração (portfólio/processos seletivos). Cópia, reuso ou redistribuição não são permitidos sem autorização dos autores — ver [LICENSE](LICENSE).

---

## O problema

Micro e pequenas empresas brasileiras raramente têm uma equipe de suporte dedicada. Segundo o Sebrae (2025), **80% dos pequenos negócios de serviço usam o WhatsApp** como canal principal de atendimento, e **apenas 6% usam algum CRM**. O resultado: pedidos espalhados em conversas soltas, sem protocolo, sem priorização por gravidade e sem histórico consultável.

## A solução

O Vigil é um sistema de chamados multiempresa onde um **agente de IA ocupa o primeiro nível de suporte (Tier 1)**:

- Recebe chamados pelo **portal web** e pelo **WhatsApp Business**, agrupando mensagens soltas enviadas em sequência.
- **Classifica categoria e severidade (SEV1–SEV4)** automaticamente e calcula os prazos de SLA da empresa.
- Busca uma resposta na **base de conhecimento da empresa via RAG** (Retrieval-Augmented Generation) e só responde quando há respaldo real nos trechos recuperados, com citação obrigatória da fonte.
- **Escala para um técnico humano** sempre que a confiança for baixa, a severidade for crítica (SEV1) ou o cliente recusar a solução — nunca inventa uma resposta sem base.
- Organiza a fila técnica por **severidade e prazo de SLA** (não por ordem de chegada), com alertas de risco de violação e orçamento de erro da IA no estilo SRE.

## Diferenciais técnicos

- **Canal nativo em WhatsApp Business**, com agrupamento de mensagens soltas enviadas em sequência — a maior parte das soluções de helpdesk do mercado é pensada para e-mail/chat web.
- **Pacotes de conhecimento por segmento**, para que a IA já responda desde o primeiro dia mesmo sem uma base própria cadastrada ("cold start" do pequeno negócio).
- **LGPD nativo**: mascaramento de CPF, telefone e e-mail antes de qualquer envio ao provedor de IA.

## Arquitetura e stack

Backend em **Python 3.12 + FastAPI**, banco **PostgreSQL 16 + pgvector** (busca vetorial e dados relacionais no mesmo lugar, multi-tenant com Row-Level Security), filas com **Redis + RQ**, IA via **Gemini** (Flash-Lite para triagem, Flash para resposta RAG), front-end **Jinja2 + HTMX + Tailwind**, tudo orquestrado com **Docker Compose** e implantado em uma **VPS com Caddy**.

```
Cliente (portal ou WhatsApp)
        │
        ▼
  Registro do chamado ──► Triagem por IA (categoria + severidade)
        │                           │
        │                           ▼
        │                  Consulta RAG na base de conhecimento
        │                           │
        │              ┌────────────┴────────────┐
        │              ▼                          ▼
        │     confiança ≥ limiar           confiança < limiar
        │     (e severidade ≠ SEV1)        ou SEV1 ou sem resposta
        │              │                          │
        │              ▼                          ▼
        │     Resposta automática          Fila técnica
        │     (cliente confirma/recusa)    (ordenada por severidade + SLA)
        ▼                                          ▼
  Histórico e auditoria  ◄─────────────────  Atendimento humano
```

Diagrama completo (fluxo em raias) em [`docs/diagramas-uml/FluxoRaias_v2.puml`](docs/diagramas-uml/FluxoRaias_v2.puml). Detalhes de stack, decisões de arquitetura e parâmetros do RAG em [`docs/04-stack-e-arquitetura.md`](docs/04-stack-e-arquitetura.md).

## Estrutura do repositório

```
docs/
├── 00-contexto-academico.md     # TG1/TG2, objetivos, equipe, cronograma
├── 01-requisitos.md             # 37 requisitos funcionais + 12 não funcionais
├── 02-fundamentacao-teorica.md  # Service Desk/ITIL, SRE, LLMs, RAG, agentes de IA
├── 03-especificacao-rag.md      # especificação completa do pipeline de RAG
├── 04-stack-e-arquitetura.md    # stack, decisões de arquitetura, modelo de dados
├── 06-prototipo-figma.md        # protótipo navegável das 10 telas
├── 07-validacao-e-testes.md     # estratégia de validação e plano de teste (TS09)
├── arquitetura-dados/           # ER (DBML) + schema físico PostgreSQL
└── diagramas-uml/                # casos de uso e fluxo em raias (PlantUML)
```

## Estado atual

Este repositório documenta a fase de **modelagem (TG1)**: requisitos, fundamentação teórica, modelo de dados, especificação do RAG e protótipo de telas no Figma — tudo validado e, em sua maior parte, já revisado pelo orientador.

Uma primeira versão navegável das 10 telas do protótipo foi implementada (FastAPI + Jinja2 + HTMX + Tailwind, dados em memória, IA simulada, 27 testes pytest), mas ainda não foi publicada neste repositório. A implementação real — banco PostgreSQL, triagem e RAG com Gemini, integração com WhatsApp — está planejada para o **TG2 (jan–jul/2027)**.

## Licença

Projeto acadêmico. Repositório publicado só para fins de demonstração (portfólio, processos seletivos, avaliação na Fatec) — **todos os direitos reservados**, sem permissão de cópia, reuso ou redistribuição. Ver [LICENSE](LICENSE).
