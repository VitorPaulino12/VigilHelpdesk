# Requisitos — Vigil (Helpdesk com IA)

Levantamento de requisitos funcionais (RF) e não funcionais (RNF) do TG1, com prioridade (Essencial / Importante / Desejável) e o objetivo específico de cada um. 37 RFs + 12 RNFs.

## Requisitos Funcionais

| ID | Ator / Categoria | Requisito | Descrição | Prioridade | Objetivo relacionado |
|----|----|----|----|----|----|
| RF001 | Cliente | Cadastrar-se | Cadastro no portal com nome, e-mail e senha, com aceite dos termos de uso e da LGPD. | Essencial | Portal centralizado |
| RF002 | Cliente, Técnico, Administrador | Fazer login | Autenticação por e-mail e senha, com recuperação de senha por e-mail. | Essencial | Portal centralizado |
| RF003 | Cliente | Abrir chamado pelo portal | Abertura de chamado com título e descrição; o sistema gera um número de protocolo. | Essencial | Portal centralizado |
| RF004 | Sistema (agente de IA) | Categorizar chamado | A IA sugere a categoria a partir da descrição; cliente ou técnico pode ajustar. | Importante | Triagem automática |
| RF005 | Sistema | Registrar chamado | Armazena cliente, empresa, canal de origem, status, severidade e datas. | Essencial | Portal centralizado |
| RF006 | Sistema (agente de IA) | Analisar chamado | A IA analisa o conteúdo, incluindo mensagens agrupadas do WhatsApp. | Essencial | Triagem automática |
| RF007 | Sistema (agente de IA) | Classificar severidade | Classifica em SEV1–SEV4 e calcula os prazos de SLA da empresa. | Essencial | Triagem automática |
| RF008 | Sistema (agente de IA) | Consultar base de conhecimento (RAG) | Busca os trechos mais relevantes por similaridade semântica, isolado por empresa. | Essencial | IA com RAG |
| RF009 | Sistema (agente de IA) | Sugerir solução automática | Envia solução só se houver trechos relevantes, confiança ≥ limiar e severidade ≠ SEV1. | Essencial | Resolver chamados simples |
| RF010 | Sistema | Encaminhar para fila técnica | Escala quando confiança baixa, base sem resposta, IA indisponível, SEV1 ou recusa do cliente. | Essencial | Encaminhar complexos |
| RF011 | Sistema (agente de IA) | Gerar resumo para o técnico | Resumo do chamado escalado: problema, tentativas e severidade. | Importante | Encaminhar complexos |
| RF012 | Cliente | Acompanhar chamado | Visualização de status, severidade e histórico de mensagens. | Essencial | Portal centralizado |
| RF013 | Técnico | Assumir chamado e atualizar status | Assumir chamados da fila técnica e atualizar o atendimento. | Essencial | Encaminhar complexos |
| RF014 | Sistema | Manter histórico | Registra cada alteração (status, responsável, autor, data), inclusive ações da IA. | Essencial | Portal centralizado |
| RF015 | Administrador | Gerenciar base de conhecimento | Cadastro, edição, publicação e arquivamento de artigos; publicação gera trechos e embeddings. | Essencial | IA com RAG |
| RF016 | Administrador | Gerenciar usuários | Cadastro, edição e desativação de usuários da empresa, com perfil. | Importante | Portal centralizado |
| RF017 | Sistema | Automatizar fluxos internos | Notificações, novas tentativas e tarefas agendadas no próprio backend (sem n8n). | Importante | Triagem automática |
| RF018 | Sistema | Notificar usuário | Notifica cliente e técnico por portal, e-mail ou WhatsApp, com retentativa em falha. | Importante | Portal centralizado |
| RF019 | Cliente | Abrir chamado pelo WhatsApp | Abertura/resposta via WhatsApp Business; identifica pelo telefone e agrupa mensagens. | Essencial | Portal centralizado |
| RF020 | Cliente | Anexar arquivos | Anexo de imagens e documentos com limite de tamanho/tipo; dados pessoais restritos. | Importante | Portal centralizado |
| RF021 | Cliente | Confirmar ou recusar solução sugerida | Confirmação encerra o chamado; recusa encaminha para a fila técnica. | Essencial | Resolver chamados simples |
| RF022 | Técnico | Encerrar chamado | Registra a solução aplicada, grava a data e solicita avaliação. | Essencial | Encaminhar complexos |
| RF023 | Cliente | Reabrir chamado | Reabertura em até 7 dias; volta para a fila e incrementa o contador de reaberturas. | Importante | Encaminhar complexos |
| RF024 | Cliente | Avaliar atendimento | Nota de 1 a 5 e comentário opcional após o encerramento. | Importante | Indicadores e qualidade |
| RF025 | Sistema | Tratar indisponibilidade da IA | Após 3 tentativas sem resposta do provedor, aplica SEV3 e escala. | Essencial | Encaminhar complexos |
| RF026 | Sistema | Tratar ausência de resposta na base | Sem trecho acima da similaridade mínima, não gera resposta e escala. | Essencial | IA com RAG |
| RF027 | Técnico | Transformar solução em artigo | Converte a solução em rascunho de artigo, revisado pelo administrador. | Desejável | IA com RAG |
| RF028 | Administrador | Ativar pacote de conhecimento do segmento | Ativa pacotes prontos por segmento (loja virtual, clínica etc.) consultados junto com a base da empresa. | Desejável | IA com RAG |
| RF029 | Administrador | Configurar SLA e limiar de confiança | Define prazos por severidade e o limiar de confiança da IA (padrão 0,75). | Importante | Triagem automática |
| RF030 | Administrador | Ver relatórios e indicadores | Volume, % resolvido pela IA, tempos médios, cumprimento de SLA, reabertura, nota média e custo de IA. | Importante | Indicadores e qualidade |
| RF031 | Sistema | Registrar log de auditoria | Logins, falhas de login, alterações de usuários/artigos, exportações e decisões da IA, sem edição/exclusão. | Importante | Segurança e LGPD |
| RF032 | Sistema | Alertar risco de violação do SLA | Alerta o técnico (ou a fila) ao atingir 80% do prazo de resposta/resolução. | Essencial | Triagem automática |
| RF033 | Sistema | Escalar chamado com SLA violado | Marca violação, coloca no topo da fila e notifica o administrador. | Essencial | Encaminhar complexos |
| RF034 | Sistema | Ordenar fila técnica por severidade e prazo | Ordena por severidade e, dentro dela, pelo menor prazo restante. | Essencial | Triagem automática |
| RF035 | Sistema | Pausar o relógio do SLA | Pausa enquanto aguarda resposta do cliente; retoma quando ele responde. | Importante | Indicadores e qualidade |
| RF036 | Administrador | Configurar horário de atendimento | Dias, horários e feriados; SLA contado só em horário de atendimento. | Importante | Triagem automática |
| RF037 | Técnico | Registrar postmortem de SEV1 | Causa, impacto, linha do tempo e ação preventiva, sem culpa individual; pode virar artigo. | Importante | Indicadores e qualidade |

## Requisitos Não Funcionais

| ID | Categoria | Requisito | Descrição | Prioridade |
|----|----|----|----|----|
| RNF001 | Segurança | Proteção de acesso | Senhas com hash (Argon2/bcrypt), HTTPS e validação de assinatura dos webhooks do WhatsApp. | Essencial |
| RNF002 | Privacidade (LGPD) | Tratamento de dados pessoais | Coleta mínima, aceite de termos, exportação/exclusão de dados, aviso de transferência internacional e mascaramento de CPF/telefone antes de enviar à IA. | Essencial |
| RNF003 | Segurança | Isolamento entre empresas | Toda consulta filtra por empresa; Row-Level Security no banco. | Essencial |
| RNF004 | Confiabilidade da IA | Rastreabilidade das respostas | Respostas automáticas só com trechos recuperados; cada decisão registra modelo, trechos, confiança, custo e tempo. | Essencial |
| RNF005 | Desempenho | Tempo de triagem | Triagem e resposta automática em até 15 s em 95% dos chamados (meta a validar). | Importante |
| RNF006 | Disponibilidade | Disponibilidade e tolerância a falhas | Meta de 99% de disponibilidade mensal; mensagens em fila durante falhas da IA. | Importante |
| RNF007 | Custo | Controle de custo da IA | Mede custo por chamado/empresa e alerta a 80% do teto do plano. | Importante |
| RNF008 | Usabilidade | Uso pelo celular e acessibilidade | Portal responsivo, WCAG 2.1 AA nos fluxos de abrir/acompanhar chamado. | Desejável |
| RNF009 | Idioma | Português do Brasil | Interface, notificações e respostas da IA em pt-BR. | Essencial |
| RNF010 | Manutenibilidade | Testes automatizados | pytest cobrindo triagem, escalonamento e falhas da IA. | Importante |
| RNF011 | Confiabilidade (SRE) | SLOs e SLIs do sistema | Disponibilidade do portal/webhook, tempo de triagem, cumprimento de SLA e taxa de reabertura. | Essencial |
| RNF012 | Confiabilidade (SRE) | Orçamento de erro da IA | Reabertura > 10%/mês eleva o limiar de confiança da empresa até normalizar. | Importante |

Fonte: planilha "Requisitos TG1 v2" (Google Sheets, pasta do TG). "IA" deixou de ser modelada como ator isolado — tornou-se "Sistema (agente de IA)"; "Usuário" tornou-se "Cliente".
