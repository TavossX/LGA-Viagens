# LGA Viagens

Plataforma da **LGA Viagens**, uma agência de viagens com atuação consultiva. O projeto reúne, em um único repositório, a API, o painel administrativo web, o aplicativo do passageiro e a landing page institucional.

> **Status:** em desenvolvimento. Alguns módulos estão completos e outros ainda são parciais — veja [Status de desenvolvimento](#status-de-desenvolvimento) e [Limitações conhecidas](#limitações-conhecidas).

---

## Sobre o projeto

A LGA Viagens organiza viagens do início ao fim: destinos, hospedagem, transfers, passeios e roteiros personalizados. Este repositório contém o software que dá suporte a essa operação:

- **API** para cadastro de pacotes, clientes, reservas, vouchers, notificações e autenticação.
- **Painel administrativo** para a equipe da agência gerenciar pacotes, clientes e modelos de passeio.
- **Aplicativo do passageiro** para consultar reservas, acessar vouchers com QR Code e acompanhar a viagem.
- **Landing page** estática para apresentação institucional.

## Funcionalidades implementadas

### API (`src/`)

- Autenticação JWT com dois esquemas independentes: **equipe (staff)** e **cliente (customer)**, com políticas de autorização por perfil.
- Login e cadastro de clientes, com validação de CPF e normalização de telefone brasileiro.
- CRUD de pacotes de viagem, incluindo publicação, alteração de status, duplicação e itens do pacote (hotel, transfer, passeio etc.).
- Listagem pública de pacotes publicados e listagem administrativa completa.
- Cadastro e gestão de clientes (ativar/desativar).
- Reservas e vouchers do cliente autenticado.
- Modelos de passeio (tour templates) e contatos úteis por reserva.
- Notificações: listagem, criação, marcação de leitura e registro de envio.
- Upload de imagens de capa dos pacotes (JPG/PNG/WEBP, até 5 MB, com validação do conteúdo).
- Tratamento padronizado de erros com `ProblemDetails`.
- Documentação Swagger disponível em ambiente de desenvolvimento.

### Painel administrativo (`web/`)

- Login de equipe com proteção de rotas.
- Dashboard com cartões de indicadores (métricas ainda são estáticas — ver limitações).
- Listagem e busca de pacotes, criação/edição, publicação e duplicação.
- Upload de imagem de capa no formulário de pacote.
- Gestão de clientes.
- Gestão de modelos de passeio.
- Autocomplete de cidades e países usando a API pública do IBGE.

### Aplicativo do passageiro (`mobile/`)

- Login e cadastro de cliente.
- Lista e detalhes de reservas.
- Vouchers com QR Code.
- Cache local e armazenamento seguro de tokens.
- Exclusão de conta.
- Abertura das páginas legais (privacidade, termos, cookies, reembolso, acessibilidade).

### Landing page (`landing/`)

- Página institucional estática em HTML/CSS/JS, com seções de serviços, viagens realizadas, processo, equipe e orçamento.

## Tecnologias

| Camada | Tecnologias |
|--------|-------------|
| API | .NET 9, ASP.NET Core, Entity Framework Core 9, Npgsql (PostgreSQL), FluentValidation, JWT Bearer, Swashbuckle (Swagger) |
| Banco de dados | PostgreSQL 16 |
| Painel web | React 18, TypeScript, Vite 6, Chakra UI 2, Zustand, React Router 6, Axios, React Hook Form, Zod, Oxlint |
| App mobile | Flutter, Dart, Dio, Flutter Secure Storage, Shared Preferences, QR Flutter, URL Launcher, Screen Brightness |
| Landing | HTML, CSS e JavaScript estáticos |

## Estrutura do projeto

```
LGA-Viagens/
├── src/
│   ├── TravelAgency.Domain/          # Entidades, enums e regras de domínio
│   ├── TravelAgency.Application/     # DTOs, validadores, interfaces e segurança
│   ├── TravelAgency.Infrastructure/  # EF Core, migrations, serviços e seed
│   └── TravelAgency.Api/             # Controllers, middleware, configuração
├── web/                              # Painel administrativo (React + Vite)
├── mobile/                           # Aplicativo do passageiro (Flutter)
├── landing/                          # Landing page institucional estática
├── docs/
│   └── lgpd/                         # ROPA e plano de resposta a incidentes
├── AUDITORIA-JURIDICA.md             # Auditoria de conformidade legal
├── BRAND_GUIDELINES.md               # Diretrizes de marca
├── docker-compose.yml                # PostgreSQL para desenvolvimento
├── TravelAgency.sln                  # Solução .NET
└── .env.example                      # Referência de variáveis de ambiente
```

## Requisitos

- **.NET SDK 9** (para a API)
- **Node.js 20+** e **npm** (para o painel web)
- **PostgreSQL 16** — ou **Docker** para subir o banco via `docker-compose.yml`
- **Flutter 3.47+ / Dart 3.13+** (apenas para o app mobile)
- **dotnet-ef** (ferramenta de linha de comando do Entity Framework) para aplicar migrations

## Instalação e execução

### 1. Banco de dados

Com Docker:

```bash
docker compose up -d
```

Isso sobe um PostgreSQL em `localhost:5432` com banco `travel_agency`, usuário `postgres` e senha `postgres` (apenas para desenvolvimento).

Sem Docker, crie um banco PostgreSQL equivalente e ajuste a conexão conforme a seção de variáveis de ambiente.

### 2. API

```bash
# na raiz do repositório
dotnet restore

# instale a ferramenta de migrations, caso ainda não tenha
dotnet tool install --global dotnet-ef

# aplique as migrations (comando em linha única para funcionar em qualquer shell)
dotnet ef database update --project src/TravelAgency.Infrastructure --startup-project src/TravelAgency.Api

# execute a API
dotnet run --project src/TravelAgency.Api
```

A API ficará disponível em:

- HTTP: `http://localhost:5062`
- HTTPS: `https://localhost:7119`
- Swagger (somente em `Development`): `http://localhost:5062/swagger`
- Páginas legais: `http://localhost:5062/legal/politica-de-privacidade.html`

### 3. Painel administrativo

```bash
cd web
cp .env.example .env        # Windows PowerShell: Copy-Item .env.example .env
npm install
npm run dev
```

O painel abre em `http://localhost:5173`.

### 4. App mobile

```bash
cd mobile
flutter pub get
flutter run
```

Por padrão, o app usa `http://10.0.2.2:5062` no emulador Android e `http://localhost:5062` nos demais alvos. Para apontar para outro endereço:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.0.10:5062
```

### 5. Landing page

A landing é estática. Abra `landing/index.html` no navegador ou sirva a pasta com qualquer servidor estático, por exemplo:

```bash
npx serve landing
```

## Variáveis de ambiente

A referência completa está em [`.env.example`](.env.example). Resumo:

| Variável | Onde se aplica | Descrição |
|----------|----------------|-----------|
| `ConnectionStrings__Default` | API | String de conexão do PostgreSQL |
| `Jwt__Issuer` | API | Emissor do token JWT |
| `Jwt__StaffAudience` | API | Audiência dos tokens da equipe |
| `Jwt__CustomerAudience` | API | Audiência dos tokens de clientes |
| `Jwt__Secret` | API | Segredo de assinatura (mínimo 32 bytes) |
| `Jwt__AccessTokenMinutes` | API | Validade do access token em minutos |
| `Cors__AllowedOrigins__N` | API | Origens permitidas no CORS |
| `ASPNETCORE_ENVIRONMENT` | API | `Development` habilita Swagger e o seed |
| `VITE_API_URL` | Web | URL base da API usada pelo painel |
| `API_BASE_URL` | Mobile | URL base da API via `--dart-define` |

> A API **não** carrega o arquivo `.env` automaticamente: use variáveis de ambiente do processo ou um `appsettings.*.local.json` (já ignorado pelo Git). O painel web lê `web/.env`.

## Banco de dados e migrations

O projeto usa Entity Framework Core com migrations versionadas em `src/TravelAgency.Infrastructure/Migrations`. A aplicação **não aplica migrations automaticamente**; execute `dotnet ef database update` antes de rodar a API.

Principais entidades: usuários, clientes, contas de cliente, fornecedores, pacotes de viagem, itens de pacote, reservas, itens de reserva, viajantes, vouchers, pagamentos, transações financeiras, notificações, modelos de passeio, contatos úteis, endereços, logs de auditoria e refresh tokens.

## Dados de demonstração (seed)

Em ambiente `Development`, a API executa um seed automático na inicialização que cria:

- um usuário **Owner** da equipe;
- um cliente de demonstração;
- um pacote de viagem publicado (Lisboa);
- uma reserva confirmada com viajantes e vouchers.

Credenciais de desenvolvimento (definidas em `src/TravelAgency.Api/appsettings.Development.json`):

| Perfil | E-mail | Senha |
|--------|--------|-------|
| Equipe (Owner) | `owner@lga-viagens.local` | `Owner@123456` |
| Cliente | `cliente@lga-viagens.local` | `Cliente@123456` |

> Essas credenciais e o segredo JWT de desenvolvimento são **exclusivos para uso local**. Não reutilize em produção e substitua-os por variáveis de ambiente seguras.

## Endpoints principais

Base: `/api/v1`

| Recurso | Rotas | Acesso |
|---------|-------|--------|
| Auth | `POST /auth/staff/login`, `POST /auth/customer/login`, `POST /auth/customer/register`, `GET /auth/staff/me`, `GET /auth/customer/me` | Público / autenticado |
| Pacotes | `GET /travel-packages`, `GET /travel-packages/{id}` | Público |
| Pacotes (admin) | `GET /travel-packages/admin`, `POST`, `PUT`, `PATCH /{id}/status`, `DELETE`, `POST /{id}/duplicate` | Equipe |
| Clientes | `GET/POST /customers`, `PUT /{id}`, `POST /{id}/activate`, `POST /{id}/deactivate`, `DELETE /{id}` | Equipe |
| Cliente | `GET /customer/reservations`, `GET /customer/reservations/{id}`, `GET /customer/vouchers/{id}`, `DELETE /customer/account` | Cliente |
| Modelos de passeio | `GET/POST /tour-templates`, `GET/PUT/DELETE /{id}`, `POST /{id}/activate`, `POST /{id}/deactivate` | Equipe |
| Notificações | `GET /notifications`, `POST /notifications`, `POST /notifications/send-push`, `GET /notifications/customer/me`, `POST /notifications/{id}/read` | Equipe / Cliente |
| Contatos úteis | `GET/POST /useful-contacts`, `GET/PUT/DELETE /{id}`, `GET /reservation/{reservationId}` | Equipe |
| Uploads | `POST /uploads/images` | Equipe |

## Serviços e integrações externas

- **API de Localidades do IBGE** (`servicodados.ibge.gov.br`): usada pelo painel web para autocomplete de cidades e países.
- **Google Fonts**: usada pela landing page.
- Não há integração com gateway de pagamento nem provedor de push nesta versão (as entidades de pagamento existem no domínio, mas não há endpoints expostos).

## Scripts disponíveis

### Painel web (`web/`)

```bash
npm run dev       # servidor de desenvolvimento (porta 5173)
npm run build     # type-check + build de produção
npm run lint      # Oxlint
npm run preview   # pré-visualização do build
```

### Mobile (`mobile/`)

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```

### API

```bash
dotnet build TravelAgency.sln
dotnet run --project src/TravelAgency.Api
```

## Documentação adicional

- [`AUDITORIA-JURIDICA.md`](AUDITORIA-JURIDICA.md) — auditoria de conformidade (LGPD, CDC, acessibilidade, segurança).
- [`BRAND_GUIDELINES.md`](BRAND_GUIDELINES.md) — diretrizes de marca e identidade visual.
- [`docs/lgpd/registro-de-operacoes.md`](docs/lgpd/registro-de-operacoes.md) — ROPA (registro de operações de tratamento).
- [`docs/lgpd/plano-de-resposta-a-incidentes.md`](docs/lgpd/plano-de-resposta-a-incidentes.md) — plano de resposta a incidentes.

## Status de desenvolvimento

| Módulo | Situação |
|--------|----------|
| API: autenticação, pacotes, clientes, reservas, vouchers, contatos, uploads | Implementado |
| API: notificações | Implementado no banco; envio de push **não** integra provedor externo |
| API: pagamentos e financeiro | Apenas entidades de domínio; sem endpoints |
| Painel: login, pacotes, clientes, modelos de passeio | Implementado |
| Painel: dashboard | Estrutura pronta, métricas estáticas |
| App: login/cadastro, reservas, vouchers, cache offline | Implementado |
| Landing page | Implementada (imagens de exemplo/placeholder) |

## Limitações conhecidas

- Não há suíte de testes automatizados para a API e o painel web; existe apenas um teste no app mobile (`mobile/test/`).
- Não há pipeline de CI/CD configurado.
- O dashboard do painel exibe métricas estáticas, ainda sem integração com a API.
- Não há integração com gateway de pagamento nem provedor de push.
- Em produção, configure um segredo JWT forte, restrinja o CORS e sirva a API por HTTPS.
- O build do app mobile não foi validado neste ambiente por falta do Flutter SDK (ver seção de validação no relatório de preparação).
- A landing page contém imagens de exemplo/placeholder que devem ser substituídas pelas imagens definitivas.
- Nenhuma licença de uso foi definida até o momento.

## Segurança

- Segredos e configurações locais (`.env`, `*.local.json`, chaves) estão protegidos pelo `.gitignore`.
- O segredo JWT e as credenciais de seed em `appsettings.Development.json` são **somente para desenvolvimento**.
- Uploads de imagem são validados por tipo e conteúdo, com limite de 5 MB.
- A API aplica cabeçalhos de segurança básicos e padroniza erros com `ProblemDetails`.

## Licença

Não definida. Defina uma licença antes de publicar o repositório publicamente, caso queira permitir reutilização do código.
