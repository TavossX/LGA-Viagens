# Plano de Resposta a Incidentes de Privacidade e Segurança

**Versão:** 1.0
**Data:** 23 de novembro de 2026
**Classificação:** Interno – Restrito
**Responsável pela manutenção:** Encarregado (DPO) / Líder de Segurança

---

## 1. Objetivo

Estabelecer procedimentos padronizados para detectar, responder, conter, erradicar, recuperar e comunicar incidentes que afetem a confidencialidade, integridade ou disponibilidade de dados pessoais tratados pela **[[PREENCHER: razão social]]**, em conformidade com a LGPD (art. 48), Marco Civil da Internet e boas práticas (NIST SP 800-61, ISO 27035).

---

## 2. Escopo

Aplica-se a todos os sistemas, bases de dados, redes, dispositivos e processos que tratam dados pessoais de passageiros, viajantes, staff e terceiros, incluindo:
- API (.NET 9 / PostgreSQL)
- Painel administrativo (React / Chakra UI)
- Aplicativo mobile (Flutter)
- Provedores de nuvem, e-mail, hospedagem, SIEM
- Canais de atendimento (WhatsApp, e-mail, telefone)

---

## 3. Definições

| Termo | Definição |
|-------|-----------|
| **Incidente de privacidade** | Evento que cause ou possa causar destruição, perda, alteração, divulgação ou acesso não autorizado a dados pessoais (LGPD, art. 5º, XII). |
| **Incidente de segurança** | Violação de política de segurança (ex.: acesso não autorizado, malware, vazamento de credenciais). |
| **Risco relevante** | Probabilidade de dano significativo ao titular (discriminação, fraude, roubo de identidade, prejuízo financeiro, exposição de dados sensíveis). |
| **ANPD** | Autoridade Nacional de Proteção de Dados. |

---

## 4. Equipe de Resposta (CSIRT – Privacy)

| Papel | Responsável | Contato |
|-------|-------------|---------|
| **Coordenador do Incidente (IC)** | [[PREENCHER: nome]] – CTO / Líder de Engenharia | [[PREENCHER: telefone/e-mail]] |
| **Encarregado / DPO** | [[PREENCHER: nome]] | [[PREENCHER: e-mail DPO]] |
| **Líder de Segurança** | [[PREENCHER: nome]] | [[PREENCHER: contato]] |
| **Comunicação / Jurídico** | [[PREENCHER: nome]] | [[PREENCHER: contato]] |
| **Operações / DevOps** | [[PREENCHER: nome]] | [[PREENCHER: contato]] |
| **Suporte / Atendimento** | [[PREENCHER: nome]] | [[PREENCHER: contato]] |

> **Escalação:** Se o IC não estiver disponível em 30 min, o DPO assume. Se o DPO não estiver disponível, o sócio-diretor assume.

---

## 5. Classificação de Severidade

| Nível | Critério | Tempo de Resposta Inicial | Notificação ANPD | Comunicação ao Titular |
|-------|----------|---------------------------|------------------|------------------------|
| **Crítico (P1)** | Dados sensíveis expostos (saúde, biométricos, crianças); acesso root/admin confirmado; ransomware; > 1.000 titulares afetados | **≤ 1 hora** | **Sim (≤ 48h)** | **Sim (≤ 48h)** |
| **Alto (P2)** | Dados pessoais não sensíveis expostos (nome, CPF, e-mail, telefone); acesso não autorizado a painel/admin; 100–1.000 titulares | **≤ 4 horas** | **Sim (≤ 48h)** | **Avaliar (≤ 72h)** |
| **Médio (P3)** | Tentativa de intrusão bloqueada; vazamento de metadados/logs sem PII; < 100 titulares | **≤ 8 horas** | **Avaliar** | **Não (salvo se risco)** |
| **Baixo (P4)** | Falha de configuração sem exposição; phishing reportado sem sucesso; falso positivo | **≤ 24 horas** | **Não** | **Não** |

---

## 6. Fases de Resposta

### 6.1 Detecção e Relato
- **Fontes:** Alertas de SIEM/WAF, logs de auditoria, relatos de staff/usuários, provedores, varreduras, mídia.
- **Canal único de relato:** `security@[[PREENCHER: domínio]]` + telefone de plantão 24/7.
- **Formato mínimo de relato:** Data/hora, descrição, sistemas afetados, dados envolvidos (categorias), indícios de exploração, ações já tomadas.

### 6.2 Triagem e Classificação (≤ 30 min após relato)
1. IC confirma se é incidente real (falso positivo → encerra com registro).
2. Define severidade (tabela §5) e ativa equipe.
3. Registra no **Registro de Incidentes** (planilha/sistema) com ID sequencial (INC-YYYYMMDD-XXX).

### 6.3 Contenção (Imediata, paralela à triagem)
| Ação | Responsável | Prazo |
|------|-------------|-------|
| Isolar sistema/segmento de rede comprometido | DevOps | ≤ 1h (P1/P2) |
| Revogar credenciais/tokens comprometidos | Engenharia | ≤ 30 min |
| Bloquear IPs/atores maliciosos no WAF/Firewall | DevOps | ≤ 1h |
| Preservar evidências (snapshots, logs imutáveis) | Segurança | Imediato |
| Desativar contas de staff comprometidas | IC + RH | ≤ 1h |

> **Regra:** Não apagar logs, não reinstalar sistemas antes da perícia (salvo autorização do IC).

### 6.4 Investigação e Análise de Impacto
- **Escopo:** Quais bases, tabelas, arquivos, APIs foram acessadas/modificadas/exfiltradas.
- **Dados afetados:** Categorias, volume, titulares identificáveis, sensibilidade.
- **Vetor de ataque:** Phishing, credencial vazada, vulnerabilidade (CVE), insider, supply chain.
- **Ferramentas:** Análise de logs (auditoria, acesso DB, WAF, CloudTrail), forense de disco/memória se necessário.
- **Resultado:** Relatório técnico de impacto (confidencial) para subsidiar notificações.

### 6.5 Erradicação
- Remover malware/backdoors, corrigir vulnerabilidade (patch, configuração), rotacionar **todas** as credenciais/secrets potencialmente expostas (JWT secret, chaves de API, senhas de banco, certificados).
- Validar em ambiente de staging antes de restaurar produção.

### 6.6 Recuperação
- Restaurar a partir de backups íntegros (verificar ponto de restauração anterior à intrusão).
- Monitoramento intensificado (logging nível DEBUG, alertas sensíveis) por **14 dias**.
- Testes de penetração dirigidos ao vetor explorado.

### 6.7 Comunicação e Notificação

#### ANPD (art. 48 LGPD)
- **Quando:** Incidente com risco relevante ao titular (P1/P2 confirmados).
- **Prazo:** **≤ 48 horas** após ciência do incidente.
- **Canal:** Formulário eletrônico da ANPD / e-mail `incidentes@anpd.gov.br`.
- **Conteúdo mínimo:** Natureza dos dados, categorias de titulares, prováveis consequências, medidas adotadas, contatos do DPO.

#### Titulares Afetados
- **Quando:** Risco relevante confirmado (P1; P2 se houver risco de fraude/roubo de identidade).
- **Prazo:** **≤ 48h (P1) / ≤ 72h (P2)** após confirmação do risco.
- **Canal:** E-mail transacional (template aprovado pelo jurídico) + publicação no site/app se volume alto.
- **Conteúdo:** Descrição clara do ocorrido, dados envolvidos, riscos, medidas de proteção (troca de senha, monitoramento de CPF, canais de apoio), contatos do DPO.

#### Autoridades Adicionais
- **Polícia Civil / Delegacia de Crimes Cibernéticos:** Se houver indício de crime (invasão, extorsão, vazamento doloso).
- **Banco Central / CVM / ANS / ANATEL:** Se aplicável ao setor.
- **Fornecedores/Parceiros:** Se dados compartilhados foram afetados (cláusula contratual).

#### Comunicação Interna
- Briefing diário para diretoria durante incidentes P1/P2.
- Comunicado geral à equipe (sem detalhes sensíveis) se houver impacto operacional.

### 6.8 Encerramento e Lições Aprendidas
- **Reunião de *post-mortem* (≤ 5 dias úteis):** Cronologia, causa raiz (5 Whys), falhas de controle, melhorias.
- **Plano de ação corretiva** com responsáveis e prazos (rastreado em *backlog* de segurança).
- Atualizar: Políticas, ROPA, Plano de Resposta, Treinamentos, Regras de WAF/SIEM, Hardening.
- Relatório final arquivado por **5 anos**.

---

## 7. Evidências e Cadeia de Custódia

- Todos os artefatos (logs, imagens de disco, capturas de tela, e-mails) devem ser hashados (SHA-256) no momento da coleta.
- Armazenamento em bucket versionado com acesso restrito (IC, DPO, Jurídico).
- Registro de quem acessou, quando e por quê.

---

## 8. Treinamento e Simulações

| Atividade | Frequência | Público |
|-----------|------------|---------|
| Treinamento de conscientização (phishing, senhas, relato) | Semestral | Todos os colaboradores |
| Simulação de incidente (tabletop exercise) | Anual | Equipe de resposta + diretoria |
| Treinamento técnico (forense, log analysis) | Anual | Engenharia / Segurança / DevOps |
| Revisão deste plano | Semestral ou após incidente P1/P2 | DPO + IC |

---

## 9. Referências Normativas

- LGPD (Lei nº 13.709/2018) – arts. 5º, 7º, 11, 18, 46, 48, 52
- Marco Civil da Internet (Lei nº 12.965/2014) – art. 15
- Decreto nº 8.771/2016 (Marco Civil – regulamento)
- NIST SP 800-61 Rev. 2 – Computer Security Incident Handling Guide
- ISO/IEC 27035 – Information Security Incident Management
- Guia da ANPD – Notificação de Incidentes de Segurança

---

## 10. Anexos (modelos mantidos em repositório separado, acesso restrito)

- A1 – Formulário de Relato de Incidente
- A2 – Template de Notificação à ANPD
- A3 – Template de Comunicação ao Titular (e-mail)
- A4 – Checklist de Contenção por Tipo de Incidente
- A5 – Matriz de Classificação de Dados (sensível vs. não sensível)
- A6 – Inventário de Ativos Críticos (bases, APIs, chaves)

---

**Aprovação:**

| Papel | Nome | Assinatura | Data |
|-------|------|------------|------|
| DPO / Encarregado | [[PREENCHER]] | | |
| CTO / Líder de Engenharia | [[PREENCHER]] | | |
| Diretor Jurídico / Sócio | [[PREENCHER]] | | |

---

*Documento confidencial. Distribuição restrita à equipe de resposta, diretoria e assessoria jurídica. Não compartilhar externamente sem autorização do DPO.*