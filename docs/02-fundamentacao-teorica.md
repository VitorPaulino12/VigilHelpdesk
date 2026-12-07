# Fundamentação Teórica — Helpdesk com IA (TG1)

Este texto é o capítulo 2 do TG1 e sustenta cada decisão técnica do projeto: triagem por severidade (SRE), atendimento Tier 1 (ITIL), respostas com RAG, escalonamento por limiar de confiança e entrada pelo WhatsApp. As citações seguem o formato autor-data da ABNT NBR 10520; as referências completas estão no fim. Antes de entregar, confirmem com o orientador a extensão esperada e se a seção 2.8 (mercado) entra aqui ou na Introdução.

## 2.1 Suporte técnico e Service Desk

O Service Desk é o ponto único de contato entre o provedor de serviços e seus usuários. No ITIL 4, ele é tratado como uma prática de gerenciamento de serviços cujo propósito é capturar a demanda por resolução de incidentes e por requisições de serviço (AXELOS, 2019). O registro de cada contato em um chamado (ticket) permite acompanhar prazos, responsabilidades e histórico.

O ITIL distingue dois tipos de demanda que o sistema precisa tratar de formas diferentes:

- **Incidente**: interrupção não planejada ou redução da qualidade de um serviço. O objetivo é restaurar a operação normal o mais rápido possível.  
- **Requisição de serviço**: pedido do usuário que faz parte da operação normal, como uma dúvida, um acesso ou uma informação.

O atendimento costuma ser organizado em níveis de suporte. O primeiro nível (Tier 1\) recebe todos os chamados, resolve os casos conhecidos e repetitivos e encaminha o restante. O segundo nível (Tier 2\) concentra técnicos com conhecimento mais aprofundado, e o terceiro (Tier 3\) envolve especialistas ou fornecedores. Esse modelo de escalonamento funcional reserva o tempo dos profissionais mais experientes para os problemas que de fato exigem sua atuação.

O Tier 1 é o nível com maior volume e menor complexidade, o que o torna o candidato natural à automação. Este projeto propõe que um agente de IA ocupe esse nível, mantendo o escalonamento para técnicos humanos como etapa obrigatória sempre que a IA não tiver segurança na resposta.

Outra prática relevante é a gestão do conhecimento, que transforma soluções já aplicadas em artigos reutilizáveis (AXELOS, 2019). No sistema proposto, essa base de conhecimento deixa de ser apenas consulta para os técnicos e passa a ser a fonte de onde o agente de IA retira suas respostas.

## 2.2 Engenharia de Confiabilidade de Sites (SRE)

A Engenharia de Confiabilidade de Sites (Site Reliability Engineering, SRE) surgiu no Google como a aplicação de práticas de engenharia de software a problemas de operação (BEYER et al., 2016). Quatro conceitos dessa abordagem orientam a priorização de chamados neste projeto.

O primeiro é a tríade de níveis de serviço. O **SLI** (Service Level Indicator) é uma medida quantitativa do serviço, como o tempo até a primeira resposta. O **SLO** (Service Level Objective) é a meta interna para esse indicador. O **SLA** (Service Level Agreement) é o compromisso firmado com o cliente, geralmente com consequências quando não cumprido (BEYER et al., 2016). No sistema, cada empresa define prazos de resposta e resolução por severidade, e esses prazos são gravados no chamado no momento da triagem.

O segundo é a classificação de incidentes por severidade, que define a urgência da resposta pelo impacto no serviço, e não pela ordem de chegada. O projeto adota quatro níveis:

| Severidade | Critério | Tratamento no sistema |
| :---- | :---- | :---- |
| SEV1 — crítica | Serviço parado para muitos usuários | Sempre escalada para humano, mesmo com alta confiança da IA |
| SEV2 — alta | Função importante degradada, sem contorno | IA pode orientar; escala se a confiança for baixa |
| SEV3 — média | Problema com contorno disponível | IA tenta resolver; escala se a confiança for baixa |
| SEV4 — baixa | Dúvida, orientação ou pedido simples | Principal alvo da resolução automática |

Medir o SLA não basta: o sistema precisa agir para cumpri-lo. Por isso a fila técnica é ordenada pela severidade e pelo menor prazo restante, e não pela ordem de chegada. O técnico recebe um alerta quando 80% do prazo foi consumido, e um chamado com prazo vencido sobe para o topo da fila e é comunicado ao administrador.

Dois ajustes tornam a contagem justa. O relógio do SLA é pausado enquanto o chamado aguarda resposta do cliente, para que a demora do cliente não conte contra o atendimento. E os prazos correm apenas no horário de atendimento configurado pela empresa, o que é essencial para pequenos negócios que não atendem fora do expediente.

O terceiro é o postmortem sem culpados, análise feita após um incidente para entender causas e evitar recorrência, sem buscar responsáveis individuais (BEYER et al., 2016). No projeto, esse princípio aparece de forma simplificada: a solução de um chamado escalado pode ser transformada em artigo da base, de modo que o mesmo problema seja resolvido pela IA na próxima ocorrência.

O quarto é o orçamento de erro (error budget). Se o SLO de disponibilidade de um serviço é de 99,9%, os 0,1% restantes são uma margem de falhas aceitável; quando essa margem se esgota, a equipe prioriza confiabilidade em vez de novas mudanças (BEYER et al., 2016). O projeto aplica a mesma lógica à IA: o SLO de qualidade é manter a taxa de reabertura dos chamados resolvidos pela IA abaixo de 10% no mês. Se o orçamento se esgota, o sistema eleva o limiar de confiança da empresa, e a IA passa a escalar mais chamados até a qualidade voltar ao objetivo.

## 2.3 Inteligência Artificial e Modelos de Linguagem de Grande Escala

A Inteligência Artificial (IA) estuda agentes que percebem o ambiente e agem para atingir objetivos (RUSSELL; NORVIG, 2021). Dentro dela, o Processamento de Linguagem Natural (PLN) trata da compreensão e da geração de texto, que é exatamente a forma como os chamados chegam ao suporte.

Os Modelos de Linguagem de Grande Escala (Large Language Models, LLMs) são redes neurais treinadas em grandes volumes de texto para prever a próxima palavra de uma sequência. A arquitetura que viabilizou esses modelos é o Transformer, baseada no mecanismo de atenção, que permite ao modelo relacionar cada palavra com todas as outras do texto (VASWANI et al., 2017). Brown et al. (2020) mostraram que, a partir de certa escala, um LLM executa tarefas novas apenas a partir de instruções e poucos exemplos no próprio texto de entrada (prompt), sem novo treinamento. Em português brasileiro, Araújo, Melo e Figueiredo (2024) compararam modelos como ChatGPT e Sabiá em análise de sentimentos e observaram que os resultados variam conforme a tarefa e as condições de uso, o que reforça a necessidade de avaliar o modelo escolhido no domínio do próprio projeto.

Essa capacidade permite usar um mesmo modelo para várias etapas da triagem: categorizar o chamado, estimar a severidade, resumir o caso para o técnico e redigir a resposta ao cliente. Cada etapa é definida por um prompt diferente, sem a necessidade de treinar um classificador específico.

Os LLMs têm limitações que afetam diretamente um sistema de suporte:

- **Alucinação**: o modelo pode gerar texto fluente, mas incorreto ou sem base em qualquer fonte (JI et al., 2023). Em suporte, isso significa orientar o cliente a fazer algo errado. Silva et al. (2026) mostram que essas inconsistências também afetam a segurança da informação e as decisões apoiadas nesses sistemas.  
- **Conhecimento congelado**: o modelo só conhece o que estava nos dados de treinamento e não sabe nada sobre os produtos, políticas e procedimentos de uma empresa específica.  
- **Custo e latência**: cada chamada ao modelo consome tokens, que são cobrados, e leva segundos para responder.

As duas primeiras limitações motivam o uso de RAG (seção 2.4) e do escalonamento por confiança (seção 2.5). A terceira orienta a escolha de modelos menores e mais baratos para tarefas simples, como a triagem.

## 2.4 Geração Aumentada por Recuperação (RAG)

A Geração Aumentada por Recuperação (Retrieval-Augmented Generation, RAG) combina um mecanismo de busca com um modelo gerador: antes de responder, o sistema recupera trechos relevantes de uma base de documentos e os entrega ao modelo junto com a pergunta (LEWIS et al., 2020). A resposta passa a ser fundamentada em conteúdo da própria empresa, o que reduz alucinações e permite atualizar o conhecimento sem retreinar o modelo (GAO et al., 2023). Cardoso e Ferneda (2026) tratam essa combinação como uma forma de contextualizar as respostas com informações recuperadas e discutem também suas implicações éticas.

O processo tem duas fases. Na **ingestão**, cada artigo da base é dividido em trechos (chunks) de algumas centenas de tokens, e cada trecho é convertido em um embedding: um vetor numérico que representa o significado do texto, de modo que textos semelhantes geram vetores próximos (REIMERS; GUREVYCH, 2019). Na **consulta**, o texto do chamado também vira um vetor, e o sistema busca os trechos cujos vetores estão mais próximos, geralmente pela similaridade de cosseno.

\[Figura: pipeline RAG do projeto — ingestão (artigo → trechos → embedding → índice HNSW no pgvector) e consulta (chamado → embedding da pergunta → busca dos 5 trechos mais próximos, filtrada pelo id\_empresa → LLM responde com os trechos). Ver a versão editável no link do topo.\]

A ingestão roda uma vez por artigo; a consulta roda a cada chamado e só enxerga vetores da mesma empresa.

Comparar a pergunta com todos os vetores da base fica lento conforme a base cresce. Por isso são usados índices de vizinhos mais próximos aproximados, como o HNSW (Hierarchical Navigable Small World), que organiza os vetores em um grafo de várias camadas e encontra os mais próximos sem percorrer a base inteira (MALKOV; YASHUNIN, 2020).

Neste projeto, os vetores ficam no próprio PostgreSQL, por meio da extensão pgvector, que adiciona o tipo `vector` e índices HNSW ao banco relacional (PGVECTOR, 2024). A escolha evita um banco vetorial separado, reduz custo de infraestrutura e permite filtrar a busca pela empresa (tenant) na mesma consulta SQL, garantindo que um cliente nunca receba conteúdo de outra empresa.

Dois cuidados de projeto decorrem da literatura. Trechos grandes demais diluem a informação relevante, e trechos pequenos demais perdem o contexto (GAO et al., 2023). Além disso, quando nenhum trecho atinge uma similaridade mínima, o sistema não deve gerar resposta: o chamado vai direto para a fila técnica.

## 2.5 Agentes de IA e escalonamento com humano no circuito

Um agente baseado em LLM é um sistema em que o modelo não apenas gera texto, mas decide quais ações executar, como consultar uma base, chamar uma ferramenta ou encaminhar uma tarefa (WANG et al., 2024). O padrão ReAct, que intercala raciocínio e ação em ciclos, mostrou que essa combinação melhora a precisão e torna as decisões do modelo mais interpretáveis (YAO et al., 2023). Em um exemplo brasileiro, Neto et al. (2025) propuseram um sistema multiagente baseado em LLM, integrado a uma base de conhecimento e a um software de gerenciamento, em que agentes especializados coordenam etapas de um processo operacional.

No projeto, o agente executa um fluxo controlado, e não autônomo: o código do backend define a ordem das etapas (classificar, consultar a base, responder ou escalar), e o modelo decide apenas dentro de cada etapa. Essa escolha troca flexibilidade por previsibilidade, o que é adequado a um serviço de atendimento em que cada ação precisa ser auditável.

O ponto central é decidir quando a IA responde sozinha e quando um humano assume. A abordagem adotada é o humano no circuito (human-in-the-loop): a resposta automática só é enviada quando a confiança estimada supera um limiar configurado por empresa. Como modelos neurais tendem a superestimar a própria confiança (GUO et al., 2017), o valor informado pelo modelo não é usado isoladamente. Ele é combinado com sinais objetivos:

- similaridade dos trechos recuperados abaixo do mínimo: escala;  
- severidade SEV1: escala sempre;  
- falha ou demora do provedor de IA após novas tentativas: escala com severidade padrão;  
- cliente informa que a solução não se resolveu: escala.

Cada decisão é registrada com o modelo usado, os trechos consultados, a confiança e o custo. Esse registro permite explicar por que a IA respondeu ou escalou um chamado e, ao longo do TG2, calibrar o limiar a partir de dados reais: a taxa de reabertura dos chamados resolvidos pela IA indica se o limiar está permissivo demais.

## 2.6 Canais de atendimento e o contexto das pequenas empresas brasileiras

Para as pequenas empresas brasileiras, o canal de atendimento dominante não é um portal, e sim o WhatsApp. A Pesquisa Serviço 2025 do Sebrae, com mais de 1.300 pequenos negócios de serviço, apontou o aplicativo como principal meio de comunicação com clientes para 80% deles, enquanto a adoção média de ferramentas de CRM foi de 6% ([SEBRAE, 2025](https://agenciasebrae.com.br/cultura-empreendedora/whatsapp-e-o-principal-meio-de-comunicacao-para-80-dos-negocios-de-servico/)). Ou seja, o atendimento acontece em conversas soltas, sem registro estruturado, priorização ou histórico.

Esse cenário justifica oferecer o WhatsApp como canal de entrada de chamados, além do portal web. A integração oficial é feita pela WhatsApp Business Platform (Cloud API), em que a Meta envia cada mensagem recebida ao sistema por meio de um webhook HTTP, e o sistema responde por uma API REST (META, 2025).

Três regras da plataforma influenciam o projeto:

- **Janela de atendimento de 24 horas**: depois que o cliente envia uma mensagem, a empresa pode responder livremente por 24 horas. Fora dessa janela, só é possível enviar modelos de mensagem (templates) previamente aprovados.  
- **Cobrança por categoria**: respostas dentro da janela não são cobradas, enquanto templates de marketing, utilidade e autenticação têm preço por mensagem, que varia por país.  
- **Entrega pelo menos uma vez**: o mesmo evento de webhook pode chegar mais de uma vez, o que exige descartar duplicatas pelo identificador da mensagem.

Há também uma diferença de comportamento em relação ao portal. No WhatsApp, o cliente costuma dividir um problema em várias mensagens curtas, enviadas em sequência. Por isso, o sistema agrupa as mensagens recebidas em uma janela curta de tempo antes de enviá-las à IA, para que a triagem considere o relato completo.

## 

## 

## 

## 2.7 LGPD e segurança da informação

Chamados de suporte contêm dados pessoais: nome, telefone, e-mail e, com frequência, prints e documentos anexados. Por isso o sistema está sujeito à Lei Geral de Proteção de Dados Pessoais (BRASIL, 2018), e os pontos abaixo orientam os requisitos de segurança.

| Ponto da LGPD | O que diz | Como aparece no projeto |
| :---- | :---- | :---- |
| Controlador e operador (art. 5º) | Quem decide sobre o tratamento é o controlador; quem tratar em nome dele é o operador | A empresa cliente é controladora dos dados dos seus clientes; a plataforma atua como operadora |
| Princípios (art. 6º) | Finalidade, necessidade, segurança, prevenção, entre outros | Coletar só o necessário ao atendimento; marcar anexos com dado pessoal |
| Bases legais (art. 7º) | O tratamento precisa de uma hipótese legal | Execução de contrato e registro do aceite dos termos |
| Direitos do titular (art. 18\) | Acesso, correção, eliminação, entre outros | Exportar e excluir os dados de um cliente sob pedido |
| Transferência internacional (art. 33\) | Envio de dados ao exterior só nas hipóteses previstas | Provedores de LLM processam o texto fora do Brasil; isso precisa constar no contrato e na política de privacidade |
| Segurança (art. 46\) | Medidas técnicas para proteger os dados | Senhas com hash, isolamento por empresa no banco, log de auditoria, HTTPS |

A transferência internacional merece atenção especial porque é inerente ao uso de modelos hospedados por terceiros. Uma medida de minimização é mascarar dados como CPF e telefone antes de enviar o texto ao modelo, já que esses dados raramente são necessários para resolver o problema.

No banco de dados, o isolamento entre empresas é reforçado por segurança em nível de linha (Row-Level Security) do PostgreSQL, que filtra automaticamente os registros pela empresa da sessão. Assim, um erro na aplicação não expõe chamados de uma empresa a outra.

## 2.8 Trabalhos relacionados e soluções de mercado

As plataformas de helpdesk líderes já oferecem agentes de IA para o primeiro nível, o que confirma a relevância prática do problema, mas todas miram empresas com equipes de suporte estruturadas e cobram em dólar.

| Solução | Abordagem de IA | Modelo de cobrança | Lacuna para o público deste projeto |
| :---- | :---- | :---- | :---- |
| Zendesk | Agentes de IA treinados em grande volume de interações | Assinatura por agente, em dólar | Custo e complexidade de configuração para um MEI |
| Freshdesk | Assistente de IA integrado ao ticketing | Assinatura por agente, com plano gratuito limitado | Pressupõe uma equipe de atendentes |
| Intercom (Fin) | Agente que responde com base na documentação da empresa | Cobrança por resolução, cerca de US\$ 0,99 | Preço por resolução pesa para baixo volume em reais |
| Este projeto | Triagem por severidade \+ RAG \+ escalonamento por confiança | Assinatura fixa em reais com teto de chamados | Foco em WhatsApp, português, LGPD e pacotes de conhecimento por segmento |

A diferença proposta não está na técnica de IA, que é semelhante à dos grandes fornecedores, e sim no recorte: pequenas empresas que atendem pelo WhatsApp, sem equipe dedicada e sem base de conhecimento própria. Os pacotes de conhecimento por segmento tratam justamente esse último ponto.

Estudos acadêmicos brasileiros também trataram da organização e da automação do Help Desk. Cavalari e Costa (2005) modelaram e desenvolveram um sistema Help Desk para uma prefeitura, e Pilger e Hugo (2012) aplicaram o Raciocínio Baseado em Casos para apoiar a decisão dos técnicos a partir de ocorrências anteriores. Lins e Webber (2019) combinaram bases de casos e aprendizado de máquina em um Help Desk inteligente para problemas recorrentes. Vieceli, Schmitz e Ahlert (2024) usaram IA generativa com recuperação de documentos para centralizar a documentação de processos e facilitar a consulta, inclusive em um setor de Help Desk.

Esses trabalhos mostram o valor de registrar os chamados e reaproveitar soluções anteriores, princípio que este projeto mantém. A diferença está em reunir três pontos: o agente de IA responde diretamente ao cliente a partir da base de conhecimento, em vez de apenas sugerir uma solução ao técnico; o escalonamento é controlado por severidade e por limiar de confiança; e a entrada pelo WhatsApp atende pequenas empresas sem equipe de suporte.

## Referências

ARAÚJO, Gladson de; MELO, Tiago de; FIGUEIREDO, Carlos Maurício S. Explorando a eficácia das linguagens generativas em tarefas de análise de sentimentos no português brasileiro. **Linguamática**, v. 16, n. 2, p. 41-58, 2024\. DOI: 10.21814/lm.16.2.433.

AXELOS. **ITIL Foundation**: ITIL 4 edition. Norwich: TSO, 2019\.

BEYER, Betsy; JONES, Chris; PETOFF, Jennifer; MURPHY, Niall Richard (org.). **Site Reliability Engineering**: how Google runs production systems. Sebastopol: O'Reilly Media, 2016\.

BRASIL. Lei nº 13.709, de 14 de agosto de 2018\. Lei Geral de Proteção de Dados Pessoais (LGPD). **Diário Oficial da União**, Brasília, DF, 15 ago. 2018\.

BROWN, Tom B. et al. Language models are few-shot learners. In: ADVANCES IN NEURAL INFORMATION PROCESSING SYSTEMS, 33., 2020\. **Proceedings** \[...\]. \[S. l.\]: Curran Associates, 2020\. p. 1877-1901.

CARDOSO, Fabio; FERNEDA, Edberto. A contribuição da Retrieval-Augmented Generation para a Ciência da Informação: inovações, aplicações e implicações éticas. In: ENCONTRO EDICIC IBÉRICO, 11., 2026\. **Anais** \[...\]. DOI: 10.34630/xiedicic.vi.6699.

CAVALARI, Gabriel O. T.; COSTA, Heitor A. X. Modelagem e desenvolvimento de um sistema Help-Desk para a Prefeitura Municipal de Lavras \- MG. **Revista Eletrônica de Sistemas de Informação**, v. 4, n. 2, 2005\. DOI: 10.21529/RESI.2005.0402004.

GAO, Yunfan et al. Retrieval-augmented generation for large language models: a survey. **arXiv**, 2023\. arXiv:2312.10997.

GUO, Chuan; PLEISS, Geoff; SUN, Yu; WEINBERGER, Kilian Q. On calibration of modern neural networks. In: INTERNATIONAL CONFERENCE ON MACHINE LEARNING, 34., 2017, Sydney. **Proceedings** \[...\]. \[S. l.\]: PMLR, 2017\. v. 70, p. 1321-1330.

JI, Ziwei et al. Survey of hallucination in natural language generation. **ACM Computing Surveys**, v. 55, n. 12, p. 1-38, 2023\.

LEWIS, Patrick et al. Retrieval-augmented generation for knowledge-intensive NLP tasks. In: ADVANCES IN NEURAL INFORMATION PROCESSING SYSTEMS, 33., 2020\. **Proceedings** \[...\]. \[S. l.\]: Curran Associates, 2020\. p. 9459-9474.

LINS, Evandro Mesales Vidi; WEBBER, Carine Geltrudes. Integração entre bases de casos e Machine Learning: uma proposta de Help Desk inteligente. **Scientia cum Industria**, v. 7, n. 2, p. 148-155, 2019\. DOI: 10.18226/23185279.v7iss2p148.

MALKOV, Yu. A.; YASHUNIN, D. A. Efficient and robust approximate nearest neighbor search using hierarchical navigable small world graphs. **IEEE Transactions on Pattern Analysis and Machine Intelligence**, v. 42, n. 4, p. 824-836, 2020\.

META. **WhatsApp Business Platform**: Cloud API. Disponível em: [https\://developers.facebook.com/docs/whatsapp/cloud-api](https://developers.facebook.com/docs/whatsapp/cloud-api). Acesso em: 6 out. 2026\.

NETO, Antonio; ALMEIDA, Carolina Stephanie Jeronimo de; MACEDO, Rodrigo Drummond; DUQUE, Arley Henrique; ALMEIDA, Sandro Jeronimo de. Proposta de um sistema multiagentes baseado em LLM: integração em um software de gerenciamento e otimização de carregamento e descarregamento de navios. In: SBAI-SBSE, 2025\. **Anais** \[...\]. DOI: 10.29327/1842969.1-388.

PGVECTOR. **pgvector**: open-source vector similarity search for Postgres. 2024\. Disponível em: [https\://github.com/pgvector/pgvector](https://github.com/pgvector/pgvector). Acesso em: 6 out. 2026\.

PILGER, Diego Joel; HUGO, Marcel. Aplicação de raciocínio baseado em casos no suporte à decisão de um sistema Web de Help Desk. **Revista Brasileira de Contabilidade e Gestão**, v. 1, n. 2, p. 1-9, 2012\. DOI: 10.5965/2764747101022012001.

REIMERS, Nils; GUREVYCH, Iryna. Sentence-BERT: sentence embeddings using Siamese BERT-networks. In: CONFERENCE ON EMPIRICAL METHODS IN NATURAL LANGUAGE PROCESSING, 2019, Hong Kong. **Proceedings** \[...\]. Hong Kong: ACL, 2019\. p. 3982-3992.

RUSSELL, Stuart; NORVIG, Peter. **Artificial intelligence**: a modern approach. 4\. ed. Hoboken: Pearson, 2021\.

SEBRAE. WhatsApp é o principal meio de comunicação para 80% dos negócios de serviço. **Agência Sebrae de Notícias**, 17 out. 2025\. Disponível em: [https\://agenciasebrae.com.br/cultura-empreendedora/whatsapp-e-o-principal-meio-de-comunicacao-para-80-dos-negocios-de-servico/](https://agenciasebrae.com.br/cultura-empreendedora/whatsapp-e-o-principal-meio-de-comunicacao-para-80-dos-negocios-de-servico/). Acesso em: 6 out. 2026\.

SILVA, Kilbert; FERREIRA, Jezer; SILVEIRA, Anna; NEVES, João. Inconsistência de informações em Modelos de Linguagem de Grande Escala (LLMs) e seus impactos na Segurança da Informação. **Revista Eletrônica e-Fatec**, v. 16, n. 1, 2026\. Disponível em: https\://pesquisafatec.com.br/ojs/efatec/pt\_BR/article/view/395.

VASWANI, Ashish et al. Attention is all you need. In: ADVANCES IN NEURAL INFORMATION PROCESSING SYSTEMS, 30., 2017, Long Beach. **Proceedings** \[...\]. \[S. l.\]: Curran Associates, 2017\. p. 5998-6008.

VIECELI, João Ricardo; SCHMITZ, Mateus; AHLERT, Edson Moacir. RUGCORE: IA generativa para documentação e organização de processos. **Revista Destaques Acadêmicos**, Lajeado, v. 16, n. 4, 2024\. DOI: 10.22410/issn.2176-3070.v16i4a2024.4042.

WANG, Lei et al. A survey on large language model based autonomous agents. **Frontiers of Computer Science**, v. 18, n. 6, 2024\.

YAO, Shunyu et al. ReAct: synergizing reasoning and acting in language models. In: INTERNATIONAL CONFERENCE ON LEARNING REPRESENTATIONS, 11., 2023, Kigali. **Proceedings** \[...\]. \[S. l.: s. n.\], 2023\.

*Antes da entrega, confiram páginas, volumes e DOIs no Google Acadêmico; algumas referências foram montadas sem acesso ao texto completo.*