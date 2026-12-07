# Validação e plano de testes

## Estratégia de validação do TG1 (versão simplificada, sem RAGAS/Kappa/RLS no texto)

- **Conjunto de teste**: 30 a 50 chamados sintéticos rotulados pela equipe (categoria e severidade SEV1–SEV4), incluindo casos sem resposta na base de conhecimento.
- **Triagem**: avaliada por Precisão, Revocação, F1-Score e matriz de confusão, com atenção especial à Revocação de SEV1 (um falso negativo em severidade crítica é o pior erro possível do sistema).
- **RAG**: cenários com pergunta, artigo esperado e solução de referência; avaliação manual por fidelidade e relevância (correta / parcialmente correta / incorreta).
- **Isolamento multiempresa**: filtro por empresa na consulta SQL + teste automatizado com duas empresas de conteúdo parecido; máscara de CPF/telefone/e-mail testada com chamados sintéticos.

O TG1 entrega uma validação mais enxuta que a Especificação do RAG completa (que prevê ~100 chamados, metas numéricas fechadas, RLS no banco e calibração do limiar) — essa versão mais ambiciosa fica para o TG2.

## Plano de teste de software (disciplina TS09)

Como parte da disciplina **TS09 — Teste de Software** da Fatec, o grupo elaborou um plano de teste de software completo aplicado ao Vigil (Avaliação 2), cobrindo estratégia de teste, casos de teste e critérios de aceite para os fluxos essenciais do sistema (triagem, RAG, isolamento multiempresa e fluxo de atendimento).

## Testes automatizados (protótipo de telas)

Uma primeira versão navegável das telas foi implementada em FastAPI + Jinja2 + HTMX + Tailwind, com dados em memória e uma IA simulada seguindo a interface da especificação do RAG, acompanhada de uma suíte de **27 testes automatizados (pytest)**. Essa versão ainda não está neste repositório — ver nota em [README](../README.md#estado-atual).
