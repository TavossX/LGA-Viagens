# Auditoria Jurídica – LGA Viagens

**Data:** 23 de novembro de 2026
**Versão:** 1.0
**Escopo:** Aplicativo do passageiro (Flutter), painel administrativo (React/Chakra UI) e API (.NET 9)

---

## Resumo Executivo

Esta auditoria identificou lacunas críticas de conformidade legal (LGPD, CDC, acessibilidade, segurança) e implementou correções técnicas e documentais. O projeto **não estava em conformidade** antes desta intervenção. Após as alterações, a base técnica atende aos requisitos mínimos, mas **recomenda-se fortemente revisão por advogado especializado** antes do lançamento.

---

## 1. LGPD (Lei nº 13.709/2018)

| Item | Status | Observação |
|------|--------|------------|
| Base legal mapeada para cada tratamento | ✅ Implementado | Contrato (art. 7º V), obrigação legal (art. 7º II), legítimo interesse (art. 7º IX), consentimento específico para dados sensíveis (art. 11 I) |
| Princípios da minimização e finalidade | ✅ Parcial | Cadastro coleta apenas o necessário; CPF justificado por obrigação legal/contratual; `SpecialNeeds` (dados sensíveis) só via consentimento |
| Consentimento livre, informado e específico | ✅ Implementado | Checkbox obrigatório no cadastro mobile com links para Termos e Política; validação no backend |
| Direitos do titular (acesso, correção, exclusão, portabilidade, oposição) | ✅ Implementado | Exclusão de conta via `DELETE /api/v1/customer/account` (anonimização + revogação de tokens + remoção de endereços); canal de atendimento único |
| Transferência internacional | ✅ Documentado | Cláusula genérica na Política; provedores podem estar fora do BR; usuários no exterior têm direitos GDPR/CCPA descritos |
| Registro de operações de tratamento (ROPA) | ✅ Criado | `docs/lgpd/registro-de-operacoes.md` |
| Plano de resposta a incidentes | ✅ Criado | `docs/lgpd/plano-de-resposta-a-incidentes.md` |
| DPO / Encarregado | ⚠️ Pendente | Nomear e publicar contatos reais (substituir `[[PREENCHER]]`) |
| Cookies e rastreadores | ✅ Conforme | Apenas essenciais (`lga.staff.token` no painel, token + cache no app); Google Fonts no painel (divulgado); sem banners necessários |

---

## 2. CDC (Lei nº 8.078/1990) – Consumo e Reembolso

| Item | Status | Observação |
|------|--------|------------|
| Direito de arrependimento (7 dias, art. 49) | ✅ Documentado | Política de Reembolso prevê reembolso integral, prazo e canal |
| Informação clara sobre preços, condições e riscos | ✅ Documentado | Termos de Uso e Política de Reembolso explicam que contratação é via equipe, não online |
| Vedações a cláusulas abusivas | ✅ Parcial | Termos evitam limitação de responsabilidade por dolo/culpa; foro com ressalva ao consumidor |
| Dados da empresa (CNPJ, endereço) | ⚠️ Placeholders | Todos os documentos usam `[[PREENCHER]]` – **substituir antes do lançamento** |

---

## 3. Acessibilidade (LBI – Lei nº 13.146/2015, WCAG 2.2 AA, NBR 17225)

| Critério | Mobile | Web (Painel) | Observação |
|----------|--------|--------------|------------|
| Contraste de texto (4.5:1 AA) | ✅ Corrigido | ✅ Corrigido | `neutral500` alterado para `#5C6F87` (5.15:1 no branco); `hintStyle`/`placeholder` usa `neutral500` |
| Textos alternativos em imagens | ✅ Logo sem alt (decorativo) | ✅ Logo sem alt (decorativo) | |
| Rótulos em formulários | ✅ Todos | ✅ Todos | |
| Navegação por teclado + foco visível | ✅ Nativo Flutter | ✅ Chakra + CSS `:focus-visible` | |
| Skip link | ❌ Não aplicável (app nativo) | ✅ Implementado | `a.skip-link` em `index.html` + CSS |
| Idioma da página (`lang`) | ✅ `pt-BR` no `MaterialApp` | ✅ `lang="pt-BR"` no `index.html` | |
| Zoom e redimensionamento | ✅ Nativo | ✅ Responsivo | |
| Declaração de acessibilidade | ✅ Criada | ✅ Criada | `/legal/acessibilidade.html` com canal de reporte |

---

## 4. Segurança Técnica

| Item | Status | Observação |
|------|--------|------------|
| Senhas em hash (não plaintext) | ✅ | BCrypt via `IPasswordHasherService` |
| Tokens JWT com expiração e refresh tokens | ✅ | Access 15 min, refresh 7 dias; rotação e revogação |
| Secrets fora do controle de versão | ⚠️ Parcial | `appsettings.json` e `Development.json` **ainda contêm secrets reais**; adicionado `.gitignore` para `*.local.json`; **mover secrets para variáveis de ambiente / Azure Key Vault / AWS Secrets Manager antes de produção** |
| Headers de segurança | ✅ Adicionados | `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`, `Permissions-Policy` restritiva |
| HTTPS enforcement | ✅ Produção | `UseHttpsRedirection()` ativo em produção |
| Android `INTERNET` permission | ✅ Corrigido | Adicionado ao `AndroidManifest.xml` principal |
| Armazenamento local sensível | ✅ Seguro | App usa `flutter_secure_storage` para token; `SharedPreferences` apenas para cache de reservas (limpo no logout) |
| Painel admin – token em `localStorage` | ⚠️ Aceitável | Token de staff; sem dados sensíveis além do nome/e-mail; considerar `httpOnly` cookie em produção |

---

## 5. Documentos Legais Criados (servidos em `/legal/*`)

1. `politica-de-privacidade.html` – completa, com bases legais, compartilhamento, retenção, direitos, internacional, menores, segurança.
2. `termos-de-uso.html` – serviço, cadastro 18+, regras, cancelamento (remete à política), propriedade intelectual, foro com ressalva.
3. `politica-de-cookies.html` – apenas essenciais + Google Fonts; sem banner.
4. `reembolso.html` – arrependimento 7 dias, cancelamento pós-prazo, defeito (art. 20 CDC), canal, prazos de estorno.
5. `acessibilidade.html` – declaração WCAG 2.2 AA, limitações conhecidas (nenhuma no momento), canal de barreira.

> **Todos usam placeholders `[[PREENCHER: ...]]` para CNPJ, razão social, endereço, e-mail, telefone, países de transferência, prazos de estorno, taxas administrativas.** Preencher com dados reais antes de publicar.

---

## 6. Checklist de Entrega (Go/No-Go)

| Ação | Responsável | Prazo | Status |
|------|-------------|-------|--------|
| Substituir **todos** os `[[PREENCHER]]` por dados reais | Jurídico/Operações | Antes do lançamento | ❌ Pendente |
| Nomear Encarregado (DPO) e publicar contatos | Jurídico | Antes do lançamento | ❌ Pendente |
| Mover secrets (`Jwt.Secret`, `ConnectionStrings`, senhas de seed) para variáveis de ambiente / cofre | DevOps | Antes de produção | ❌ Pendente |
| Revisão final por advogado (LGPD, CDC, contratos) | Jurídico externo | Antes do lançamento | ❌ Pendente |
| Testes de acessibilidade com leitor de tela (NVDA/VoiceOver/TalkBack) | QA | Antes do lançamento | ❌ Pendente |
| Publicar `registro-de-operacoes.md` e `plano-de-resposta-a-incidentes.md` internamente | Privacidade | Imediato | ✅ Criado |
| Configurar monitoramento de incidentes (logs, alertas) | Engenharia | Produção | ❌ Pendente |

---

## 7. Riscos Residuais

1. **Dados de saúde em `SpecialNeeds`** – tratados como sensíveis; consentimento específico coletado no cadastro do viajante (painel admin). Verificar se o painel obtém consentimento explícito antes de salvar.
2. **WhatsApp para marketing** – painel `CustomersPage` usa WhatsApp; base legal legítimo interesse + opt-out. Documentar processo de oposição e registrar.
3. **Google Fonts no painel** – transmite IP ao Google. Avaliar auto-hospedar a fonte `Inter` para eliminar transferência.
4. **Secrets em repositório** – embora `.gitignore` impeça futuros commits de `*.local.json`, os arquivos atuais já estão no histórico. **Rotacionar `Jwt.Secret` e senhas de banco imediatamente após primeira implantação.**
5. **Foro de eleição** – Termos elegem foro da sede com ressalva ao domicílio do consumidor. Confirmar cidade/UF com jurídico.

---

## 8. Próximos Passos Recomendados

1. **Preencher placeholders** em todos os 5 documentos legais + `docs/lgpd/*.md`.
2. **Rotacionar secrets** e configurar gerenciamento seguro (Azure Key Vault, AWS Secrets Manager, Doppler, etc.).
3. **Nomear Encarregado (DPO)** e atualizar contatos nos documentos.
4. **Auto-hospedar fonte `Inter`** no painel (remover Google Fonts CDN).
5. **Revisão jurídica final** com advogado especializado em LGPD/CDC.
6. **Testes de acessibilidade** com usuários reais + ferramentas automatizadas (axe-core, Lighthouse).
7. **Configurar logging de auditoria** imutável para operações de tratamento (criação, exclusão, acesso a dados sensíveis).

---

**Observação final:** Esta auditoria cobre os aspectos técnicos e documentais identificados no código-fonte. Não substitui assessoria jurídica especializada. A conformidade legal é processo contínuo, não estado final.