# Contexto acadêmico

O Vigil nasceu como **Trabalho de Graduação (TG1/TG2)** no curso de Análise e Desenvolvimento de Sistemas da **Fatec Cruzeiro**.

- **Título**: Help Desk com IA
- **Autores**: Vitor Augusto Jardim Paulino, Fabiano José de Oliveira Neto e Giovanni Romanelli Pires
- **Orientador**: Prof. Warner Brezolin
- **Palavras-chave**: Helpdesk; Inteligência Artificial; Suporte Técnico; Retrieval-Augmented Generation (RAG); Gestão de Chamados

## Objetivo geral

Desenvolver uma solução de Helpdesk capaz de automatizar o atendimento de primeiro nível (Tier 1) de micro e pequenas empresas, recebendo chamados pelo portal web e pelo WhatsApp.

## Objetivos específicos

1. Mapear os requisitos funcionais (37 RFs) e não funcionais (12 RNFs) da plataforma, definindo perfis de acesso (Cliente, Técnico, Administrador) e canais de entrada (Portal Web e WhatsApp).
2. Desenvolver o portal web para centralização dos chamados.
3. Integrar a WhatsApp Cloud API como canal de abertura e acompanhamento de chamados.
4. Automatizar a triagem (categorização) e a classificação de severidade (SEV1 a SEV4).
5. Implementar o mecanismo RAG integrado a um agente de IA e a uma base de conhecimento.
6. Solucionar automaticamente os chamados simples e encaminhar os complexos para a equipe técnica, respeitando os prazos de SLA por severidade.
7. Validar a acurácia da triagem feita pela IA.

## Justificativa

- **Científica**: aplicação integrada e controlada de LLMs, agentes de IA e RAG na automação e triagem de um sistema de Helpdesk.
- **Social**: oferecer a micro e pequenas empresas brasileiras um atendimento organizado, ágil e de baixo custo, mantendo o WhatsApp como canal principal.
- **Pessoal**: interesse prático e acadêmico dos três autores em sistemas modernos e Inteligência Artificial aplicada.

## Escopo por entrega

- **TG1** (este repositório cobre majoritariamente esta fase): modelagem — requisitos, UML, ER, fundamentação teórica, simulação de custo, protótipo de telas no Figma. Nenhum código de produção foi escrito ainda; os testes (unitários, integração, aceitação, isolamento multiempresa) estão **planejados** para a etapa de validação, não executados.
- **TG2** (planejado para jan–jul/2027): implementação do sistema na stack definida (ver [`04-stack-e-arquitetura.md`](04-stack-e-arquitetura.md)), validação com conjunto de teste rotulado, piloto com 2–3 empresas reais e publicação em VPS.

Cronograma completo em `Cronograma TG - Helpdesk com IA (nov-2026 a jul-2027)` (Google Sheets, pasta do TG).
