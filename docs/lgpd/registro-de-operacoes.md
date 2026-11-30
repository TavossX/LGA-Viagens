# Registro de Operações de Tratamento de Dados Pessoais (ROPA)

**Controlador:** [[PREENCHER: razão social]]
**CNPJ:** [[PREENCHER: CNPJ]]
**Encarregado (DPO):** [[PREENCHER: nome do encarregado]] – [[PREENCHER: e-mail do encarregado]]
**Data da última atualização:** 23 de novembro de 2026

---

## 1. Cadastro e Autenticação do Passageiro (App Mobile)

| Campo | Detalhamento |
|-------|--------------|
| **Finalidade** | Criar e manter conta do passageiro, autenticar acesso, permitir consulta de reservas/vouchers |
| **Categoria de titulares** | Passageiros (pessoas naturais, ≥ 18 anos) |
| **Categorias de dados** | Nome completo, e-mail, telefone, CPF, senha (hash), token de acesso, refresh token |
| **Base legal** | Execução de contrato (art. 7º, V LGPD) + Obrigação legal (art. 7º, II – CPF para emissão de passagens/documentos fiscais) |
| **Origem dos dados** | Fornecidos diretamente pelo titular no cadastro |
| **Compartilhamento** | Nenhum (dados ficam no controlador); processadores de hospedagem/banco de dados e e-mail sob contrato |
| **Transferência internacional** | Provedores de nuvem podem estar em [[PREENCHER: países, ex.: EUA]]; cláusulas contratuais padrão (art. 33 LGPD) |
| **Retenção** | Dados da conta: enquanto a conta existir + prazos legais após exclusão (5 anos para fins fiscais/contábeis). Tokens: 7 dias (refresh) / 15 min (access). Cache local: até logout ou exclusão da conta |
| **Medidas de segurança** | HTTPS, hash de senha (BCrypt), tokens JWT com rotação, armazenamento seguro no dispositivo, revogação na exclusão |
| **Direitos do titular** | Acesso via app (perfil), retificação via app, exclusão via app (`Excluir minha conta`), portabilidade via solicitação ao canal de atendimento, oposição ao marketing via canal |

---

## 2. Dados de Viajantes (Reservas)

| Campo | Detalhamento |
|-------|--------------|
| **Finalidade** | Emitir passagens, vouchers, reservas junto a fornecedores (aéreas, hotéis, receptivos); atender necessidades especiais |
| **Categoria de titulares** | Passageiro titular da conta + viajantes associados (podem incluir menores) |
| **Categorias de dados** | Nome, documento (CPF/passaporte), tipo, data de nascimento, e-mail, telefone, tipo de viajante (adulto/criança/bebê), **necessidades especiais (podem constituir dados sensíveis de saúde)** |
| **Base legal** | Execução de contrato (art. 7º, V) + Obrigação legal (art. 7º, II – documentação de viagem) + Consentimento específico para necessidades especiais (art. 11, I) ou tutela da saúde (art. 11, II, f) |
| **Origem dos dados** | Fornecidos pelo titular da conta no momento da reserva (via equipe) |
| **Compartilhamento** | Fornecedores de viagem (aéreas, hotéis, receptivos, locadoras) – apenas dados necessários à prestação do serviço |
| **Transferência internacional** | Fornecedores internacionais recebem dados para emissão/embarque; cláusulas contratuais |
| **Retenção** | 5 anos após encerramento da relação contratual (obrigação fiscal/tributária e exercício regular de direitos) |
| **Medidas de segurança** | Acesso restrito à equipe via painel admin (autenticação JWT), logs de auditoria |
| **Direitos do titular** | Titular da conta acessa/consulta via app; retificação/exclusão de viajantes via equipe; menores – responsável legal exerce direitos |

---

## 3. Atendimento e CRM (WhatsApp / E-mail / Telefone)

| Campo | Detalhamento |
|-------|--------------|
| **Finalidade** | Responder dúvidas, prestar suporte, enviar comunicações de marketing (quando permitido) |
| **Categoria de titulares** | Passageiros, leads, contatos comerciais |
| **Categorias de dados** | Nome, telefone, e-mail, conteúdo das mensagens, histórico de atendimento |
| **Base legal** | Execução de contrato (art. 7º, V) + Legítimo interesse (art. 7º, IX – atendimento) + Legítimo interesse para marketing a clientes (art. 7º, IX) com opção de oposição fácil / Consentimento (art. 7º, I) |
| **Origem dos dados** | Fornecidos pelo titular no contato; capturados em interações |
| **Compartilhamento** | Provedor de e-mail [[PREENCHER]]; operadora de telefonia/WhatsApp; nenhuma venda |
| **Transferência internacional** | Provedores podem processar fora do BR; cláusulas contratuais |
| **Retenção** | Até 2 anos após último contato (atendimento); marketing – até oposição ou 2 anos sem interação |
| **Medidas de segurança** | Acesso restrito à equipe autenticada; logs |
| **Direitos do titular** | Oposição ao marketing a qualquer momento (link no e-mail / resposta "SAIR" no WhatsApp / canal de atendimento); acesso/retificação/exclusão via canal |

---

## 4. Registros de Acesso e Segurança (Logs)

| Campo | Detalhamento |
|-------|--------------|
| **Finalidade** | Segurança da informação, prevenção a fraudes, cumprimento de obrigação legal (Marco Civil da Internet, art. 15) |
| **Categoria de titulares** | Usuários do app, staff do painel |
| **Categorias de dados** | Endereço IP, data/hora, user-agent, dispositivo, ação realizada, outcome (sucesso/falha) |
| **Base legal** | Obrigação legal (art. 7º, II LGPD + art. 15 Marco Civil) + Legítimo interesse (art. 7º, IX – segurança) |
| **Origem dos dados** | Gerados automaticamente pelo sistema |
| **Compartilhamento** | Autoridades mediante ordem judicial; processadores de log/sob contrato |
| **Transferência internacional** | Provedores de log/SIEM podem estar fora do BR; cláusulas contratuais |
| **Retenção** | 6 meses (Marco Civil) – depois eliminados ou anonimizados |
| **Medidas de segurança** | Acesso restrito, integridade, retenção controlada |
| **Direitos do titular** | Acesso mediante solicitação (dados não identificam diretamente sem correlação); não se aplica portabilidade/oposição por obrigação legal |

---

## 5. Painel Administrativo (Staff)

| Campo | Detalhamento |
|-------|--------------|
| **Finalidade** | Gestão de pacotes, reservas, clientes, vouchers, usuários staff |
| **Categoria de titulares** | Colaboradores/equipe autorizada |
| **Categorias de dados** | Nome, e-mail, role, token de sessão (`lga.staff.token` em localStorage), logs de ações |
| **Base legal** | Execução de contrato de trabalho / Legítimo interesse (gestão do negócio) |
| **Origem dos dados** | Cadastro interno pela administração |
| **Compartilhamento** | Nenhum externo |
| **Retenção** | Enquanto o vínculo existir + prazos legais após desligamento |
| **Medidas de segurança** | Autenticação JWT (15 min access), HTTPS, headers de segurança, auditoria de ações sensíveis |
| **Direitos do titular** | Acesso/retificação via admin; exclusão ao desligamento (anonimização) |

---

## 6. Cookies e Tecnologias Semelhantes

| Tecnologia | Âmbito | Finalidade | Base legal | Duração |
|------------|--------|------------|------------|---------|
| `lga.staff.token` (localStorage) | Painel admin | Sessão autenticada staff | Execução de contrato / Legítimo interesse | Até logout ou expiração |
| Token de acesso (secure storage) + cache local | App mobile | Sessão autenticada passageiro + offline | Execução de contrato | Até logout / exclusão conta |
| Google Fonts (Inter) | Painel admin | Renderização de tipografia | Legítimo interesse (funcionalidade) | Sessão (sem cookies de rastreamento) |

---

**Observação:** Este registro deve ser mantido atualizado a cada nova operação de tratamento ou alteração substancial. Revisão mínima semestral.