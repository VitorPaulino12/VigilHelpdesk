# Protótipo de telas (Figma)

Protótipo navegável: **"Helpdesk com IA - Protótipo TG"**
🔗 https://www.figma.com/proto/f7vSBXFv4aW5u0OCEdNxyd/Helpdesk-com-IA---Prot%C3%B3tipo-TG

Inter, grade de 1440 px. 10 telas principais:

1. **Login**
2. **Portal do cliente**
3. **Abrir chamado** (com sugestão da IA antes do envio)
4. **Acompanhar chamado**
5. **Fila do técnico**
6. **Atendimento** (técnico)
7. **Cadastro de ativos e usuários**
8. **Painel de indicadores**
9. **Base de conhecimento**
10. **Configurações** (usuários, SLA por severidade, limiar de confiança — padrão 75%)

Previstas e ainda em desenho: tela de **pacotes de conhecimento por segmento** (RF028) e tela de **atendimento pelo WhatsApp**.

## Sistema de cores (acessibilidade AA)

| Selo | Cor de texto | Cor de fundo | Uso |
|---|---|---|---|
| Informativo | `#1F3A5F` | `#E3EAF3` | Principal / neutro informativo |
| Neutro | `#4B5563` | `#D9DEE4` | Estados neutros |
| Sucesso | `#0B6E4F` | `#DDF0E8` | Resolvido / confirmado |
| SEV2 — alerta | `#9A4507` | `#FBEBD9` | SLA em risco |
| SEV3 — rascunho | `#735A00` | `#F8F0CC` | Rascunho / atenção |
| Erro / SEV1 | `#B3261E` | — | Severidade crítica |

> No arquivo do Figma, os selos de SEV2/SEV3/neutro ainda usam as cores antigas (`#B45309`, `#8A6D00`, `#5B6572`, ≈4,3:1 — abaixo do contraste AA). Pendente: substituir pelos valores acima.
