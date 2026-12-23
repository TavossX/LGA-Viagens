# Análise Arquitetural - LGA Viagens

**Data:** 2025-11-30  
**Versão:** 1.0  
**Status:** Análise arquitetural - Não implementar funcionalidades

---

## 1. Resumo da Arquitetura Atual

### 1.1 Visão Geral
Monorepo com arquitetura em camadas (Clean Architecture):

```
src/
├── TravelAgency.Api              # API REST (ASP.NET Core 9)
├── TravelAgency.Application      # Casos de uso, DTOs, interfaces
├── TravelAgency.Domain           # Entidades, enums, regras de domínio
└── TravelAgency.Infrastructure   # EF Core, Services, Migrations, Auth

web/                              # Painel administrativo (React + Vite + Chakra UI)
mobile/                           # App mobile (Flutter)
landing/                          # Landing page estática
```

### 1.2 Tecnologias
- **Backend:** .NET 9, ASP.NET Core, EF Core 9, PostgreSQL (Supabase)
- **Frontend Web:** React 18, Vite, Chakra UI, React Router, Axios
- **Mobile:** Flutter 3.14, Dart 3.14, Dio, flutter_secure_storage
- **Infra:** Docker, Supabase (Postgres + Storage), Cloud Run, Cloudflare Pages
- **Auth:** JWT (dual audience: Staff + Customer), Refresh tokens

### 1.3 Banco de Dados (Principais Entidades)
```
Users (Staff/Admin)          CustomerAccounts + Customers
TravelPackages               PackageItems (Flight, Hotel, Tour, Transfer, etc.)
Reservations                 ReservationItems
Travelers                    Vouchers (QR, PDF, Snapshot)
Suppliers                    UsefulContacts
Notifications                FinancialTransactions
AuditLog                     RefreshTokens
```

### 1.4 Autenticação/Autorização
- **JWT Dual Audience:** `TravelAgency.Staff` (painel) + `TravelAgency.Customer` (mobile/web cliente)
- **Roles:** Owner, Manager, Agent (staff) | Customer (cliente)
- **Policies:** `StaffPolicy`, `CustomerPolicy`
- **Refresh Tokens:** Armazenados no banco, rotação automática

### 1.5 APIs Existentes (Principais)
```
POST   /api/v1/auth/staff/login
POST   /api/v1/auth/customer/login
POST   /api/v1/auth/customer/register
GET    /api/v1/auth/staff/me
GET    /api/v1/auth/customer/me

GET    /api/v1/travel-packages              (público - publicados)
GET    /api/v1/travel-packages/{id}         (público - publicado)
GET    /api/v1/travel-packages/admin        (staff)
POST   /api/v1/travel-packages              (staff)

GET    /api/v1/customer/reservations        (customer)
GET    /api/v1/customer/reservations/{id}
GET    /api/v1/customer/vouchers/{id}
DELETE /api/v1/customer/account

POST   /api/v1/uploads/images               (staff)

CRUD   /api/v1/tour-templates
CRUD   /api/v1/useful-contacts
```

---

## 2. Definição Oficial do Produto (Atualizada)

### 2.1 Três Canais com Responsabilidades Distintas

| Canal | Responsabilidade | Status |
|-------|------------------|--------|
| **Painel Administrativo** | Gestão interna (clientes, viagens, reservas, documentos, acesso) | ✅ Implementado |
| **App Mobile** | Organização/consulta de viagens **já adquiridas** (offline-first) | 🟡 Parcial (auth + reservas) |
| **WhatsApp** | Atendimento, cotação, negociação, compra | ✅ Operacional |
| **Site** | Canal comercial futuro (descoberta, cotação, eventual reserva) | 🔮 Futuro |

### 2.2 Escopo Confirmado do App Mobile
**Exclusivamente para clientes que JÁ compraram** - central de organização/consulta.

**NÃO faz:** pesquisa de pacotes, cotações, reservas, compras, marketplace.

**Funcionalidades (Dashboard, Passagens, Hospedagem, Itinerário, Documentos, Infos Úteis, Acesso Externo).**

### 2.2 Requisito Prioritário: OFFLINE-FIRST
- Sincronização prévia ("Baixar viagem")
- Acesso completo sem internet
- Indicação clara de status offline
- Última sincronização visível
- Alerta de conteúdo desatualizado

### 2.3 Controle de Acesso do Cliente
- Acesso concedido/revogado pela empresa pós-compra
- Associação cliente ↔ viagem gerenciada no painel
- Revogação/encerramento pós-viagem
- **Limitação offline:** não é possível apagar remotamente dispositivo offline

### 2.4 Arquitetura dos Canais
```
┌─────────────────────────────────────────────────────────────┐
│                    BACKEND UNIFICADO (API)                  │
├─────────────┬─────────────┬─────────────┬──────────────────┤
│  Painel     │   Mobile    │  WhatsApp   │  Site (futuro)   │
│  (Staff)    │  (Customer) │  (Atendimento)│  (Público)      │
└─────────────┴─────────────┴─────────────┴──────────────────┘
```

---

## 3. Análise de Reaproveitamento (O que já existe)

### 3.1 Backend - Totalmente Reaproveitável ✅
| Componente | Status | Observação |
|------------|--------|------------|
| Entidades (TravelPackage, PackageItem, Reservation, Voucher, etc.) | ✅ | Modelo de domínio completo |
| TravelPackageService (GetPublished, GetById) | ✅ | Listagem/detalhe para mobile |
| CustomerReservationService | ✅ | Reservas, vouchers, detalhes |
| AuthService (Customer login/register) | ✅ | Auth mobile |
| UploadController (Supabase Storage) | ✅ | Imagens de pacotes/vouchers |
| Auth JWT (dual audience) | ✅ | Separação Staff/Customer |
| Supabase Storage (bucket package-images) | ✅ | Imagens/PDFs offline |

### 3.2 APIs Faltando para Mobile (Gap Analysis)
| Funcionalidade Mobile | Endpoint Necessário | Status |
|----------------------|---------------------|--------|
| Listar pacotes publicados | `GET /api/v1/travel-packages` | ✅ Existe |
| Detalhe do pacote | `GET /api/v1/travel-packages/{id}` | ✅ Existe |
| Reservas do cliente | `GET /api/v1/customer/reservations` | ✅ Existe |
| Detalhe reserva | `GET /api/v1/customer/reservations/{id}` | ✅ Existe |
| Voucher detalhe | `GET /api/v1/customer/vouchers/{id}` | ✅ Existe |
| **Sincronização completa (download viagem)** | **`GET /api/v1/customer/travel-packages/{id}/full`** | ❌ **Falta** |
| **Status de sincronização / versão** | **`GET /api/v1/customer/travel-packages/{id}/sync-status`** | ❌ **Falta** |
| **Notificações push (futuro)** | **`POST /api/v1/customer/device-tokens`** | ❌ Futuro |

### 3.3 Mobile App - Parcial 🟡
| Componente | Status | Gap |
|------------|--------|-----|
| Auth (login/register/token store) | ✅ | Completo |
| ApiClient (Dio + interceptors) | ✅ | Completo |
| TokenStore (flutter_secure_storage) | ✅ | Completo |
| AuthRepository | ✅ | Completo |
| ReservationRepository | ✅ | Reservas/vouchers |
| **PackageRepository** | ❌ | **Falta** (catálogo + detalhe) |
| **Offline Database (Drift/SQLite)** | ❌ | **Falta** |
| **Sync Service** | ❌ | **Falta** |
| **File Storage (PDFs/Images)** | ❌ | **Falta** |
| UI: Login/Register | ✅ | Completo |
| UI: Trips/Reservations | ✅ | Listagem/detalhe |
| **UI: Package Catalog/Detail** | ❌ | **Falta** |
| **UI: Offline Sync/Download** | ❌ | **Falta** |

### 3.4 Painel Admin - Completo ✅
- CRUD TravelPackages, TourTemplates, UsefulContacts
- Gestão de Clientes, Reservas
- Upload de imagens (Supabase)
- Gestão de acesso (futuro: vincular cliente ↔ viagem)

---

## 4. Proposta: Estratégia Offline-First

### 4.1 Arquitetura de Dados Locais (Mobile)

```
┌─────────────────────────────────────────────────────────────┐
│                    MOBILE APP                                │
├─────────────────────────────────────────────────────────────┤
│  Drift (SQLite) - Banco Local                               │
│  ┌─────────────┬─────────────┬─────────────┬─────────────┐  │
│  │ TravelPack- │  Reservati- │  Package-   │   Files/    │  │
│  │  ageLocal   │   onLocal   │   ItemsLocal│   Blobs     │  │
│  └─────────────┴─────────────┴─────────────┴─────────────┘  │
├─────────────────────────────────────────────────────────────┤
│  Sync Service                                               │
│  - downloadTrip(packageId) → transaction                    │
│  - syncStatus(packageId) → version/timestamp               │
│  - incrementalSync() → delta updates                       │
├─────────────────────────────────────────────────────────────┤
│  File Manager                                               │
│  - downloadPDFs(urls) → local path                         │
│  - cacheImages(urls) → local cache                         │
│  - cleanupOrphans()                                         │
├─────────────────────────────────────────────────────────────┤
│  Connectivity Monitor                                       │
│  - online/offline detection                                │
│  - queue mutations when offline                            │
└─────────────────────────────────────────────────────────────┘
```

### 4.2 Modelo de Dados Local (Drift Schema Sugerido)

```dart
// travel_packages_local
@Table()
class TravelPackagesLocal extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text()(); // UUID string
  TextColumn get code => text()();
  TextColumn get title => text()();
  TextColumn get slug => text()();
  TextColumn get destination => text()();
  TextColumn get country => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  RealColumn get basePrice => real()();
  TextColumn get currency => text()();
  IntColumn get capacity => integer()();
  TextColumn get status => text()();
  TextColumn get coverImageUrl => text().nullable()();
  TextColumn get coverImageLocalPath => text().nullable()();
  IntColumn get version => integer()(); // para sync incremental
  DateTimeColumn get lastSyncedAt => dateTime()();
  DateTimeColumn get downloadedAt => dateTime()();
  BoolColumn get isDownloaded => boolean().withDefault(Constant(false))();
  DateTimeColumn get expiresAt => dateTime().nullable()(); // expiração offline
}

// package_items_local
@Table()
class PackageItemsLocal extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text()();
  IntColumn get packageLocalId => integer()(); // FK local
  TextColumn get type => text()(); // Flight, Hotel, Tour, etc.
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get startAt => dateTime().nullable()();
  DateTimeColumn get endAt => dateTime().nullable()();
  TextColumn get location => text().nullable()();
  TextColumn get supplierName => text().nullable()();
  RealColumn get price => real()();
  TextColumn get currency => text()();
  BoolColumn get isIncluded => boolean()();
  TextColumn get detailsJson => text().nullable()();
  IntColumn get sortOrder => integer()();
  TextColumn get voucherLocalPath => text().nullable()();
}

// reservations_local
@Table()
class ReservationsLocal extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text()();
  TextColumn get code => text()();
  TextColumn get travelPackageRemoteId => text()();
  TextColumn get packageTitle => text()();
  TextColumn get destination => text()();
  TextColumn get country => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  TextColumn get status => text()();
  TextColumn get paymentStatus => text()();
  RealColumn get totalAmount => real()();
  TextColumn get currency => text()();
  IntColumn get travelersCount => integer()();
  DateTimeColumn get lastSyncedAt => dateTime()();
}

// vouchers_local
@Table()
class VouchersLocal extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text()();
  IntColumn get reservationLocalId => integer()();
  TextColumn get reservationItemRemoteId => text().nullable()();
  TextColumn get code => text()();
  TextColumn get type => text()();
  TextColumn get status => text()();
  TextColumn get qrPayload => text()();
  DateTimeColumn get validFrom => dateTime().nullable()();
  DateTimeColumn get validUntil => dateTime().nullable()();
  TextColumn get qrImageLocalPath => text().nullable()();
  TextColumn get pdfLocalPath => text().nullable()();
}

// files_local (blobs: PDFs, imagens)
@Table()
class FilesLocal extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteUrl => text().unique()();
  TextColumn get localPath => text()();
  TextColumn get mimeType => text()();
  IntColumn get sizeBytes => integer()();
  DateTimeColumn get downloadedAt => dateTime()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  TextColumn get relatedEntityType => text().nullable()(); // voucher, package, etc.
  TextColumn get relatedEntityRemoteId => text().nullable()();
}

// sync_metadata
@Table()
class SyncMetadata extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()(); // travel_package, reservation, etc.
  TextColumn get entityRemoteId => text()();
  IntColumn get localId => integer().nullable()();
  IntColumn get serverVersion => integer()();
  DateTimeColumn get lastSyncedAt => dateTime()();
  TextColumn get etag => text().nullable()();
  BoolColumn get isDownloaded => boolean().withDefault(Constant(false))();
}
```

### 4.3 API de Sincronização (Backend - Nova)

```csharp
// GET /api/v1/customer/travel-packages/{id}/full
// Retorna TUDO necessário para offline: pacote + itens + imagens URLs + vouchers + PDFs + contatos
public record TravelPackageFullDto(
    TravelPackageDetailsDto Package,
    IReadOnlyList<PackageItemDto> Items,
    IReadOnlyList<string> ImageUrls,           // URLs Supabase Storage
    IReadOnlyList<VoucherTemplateDto> Vouchers, // templates para gerar local
    IReadOnlyList<UsefulContactDto> Contacts,
    IReadOnlyList<DocumentDto> Documents,       // PDFs extras
    SyncMetadataDto SyncMeta                    // version, etag, expiresAt
);

// GET /api/v1/customer/travel-packages/{id}/sync-status
public record SyncStatusDto(
    int ServerVersion,
    string ETag,
    DateTimeOffset? ExpiresAt,
    bool HasUpdates,
    DateTimeOffset LastModified
);

// POST /api/v1/customer/travel-packages/{id}/download-urls
// Retorna URLs assinadas (Supabase signed URLs) para download paralelo
public record DownloadUrlsDto(
    string PackageCoverUrl,
    IReadOnlyList<ItemDownloadUrl> Items,      // image, pdf, voucher pdf
    IReadOnlyList<string> DocumentUrls
);

// POST /api/v1/customer/sync
// Sync incremental - cliente envia versões locais, servidor retorna deltas
public record SyncRequest(
    IReadOnlyList<SyncItem> Items
);
public record SyncItem(
    string EntityType,      // "travel_package", "reservation", "voucher"
    string EntityRemoteId,
    int LocalVersion,
    string ETag
);
public record SyncResponse(
    IReadOnlyList<SyncDelta> Deltas,
    IReadOnlyList<string> DeletedEntityIds
);
```

### 4.4 Fluxo de Sincronização

```mermaid
sequenceDiagram
    participant Mobile
    participant API
    participant SupabaseStorage

    Mobile->>API: GET /travel-packages/{id}/sync-status
    API-->>Mobile: { version: 5, etag: "abc", expiresAt: "2026-12-10" }
    
    alt Primeira vez ou atualização
        Mobile->>API: GET /travel-packages/{id}/full
        API-->>Mobile: TravelPackageFullDto (JSON + URLs)
        Mobile->>Mobile: Salva no Drift (transaction)
        
        par Download paralelo
            Mobile->>SupabaseStorage: Download cover image
            Mobile->>SupabaseStorage: Download item images
            Mobile->>SupabaseStorage: Download voucher PDFs
            Mobile->>SupabaseStorage: Download document PDFs
        end
        Mobile->>Mobile: Salva paths locais no Drift
        Mobile->>Mobile: Atualiza SyncMetadata (version, etag, downloadedAt)
    end
    
    Mobile->>User: "Viagem pronta para offline ✓"
    Mobile->>User: "Última sincronização: 30/11/2026 14:30"
```

### 4.5 Estratégia de Expiração/Validade Offline
- **ExpiresAt** definido pelo backend (ex: 30 dias após fim da viagem, ou 90 dias após download)
- App verifica `expiresAt` ao abrir → avisa "Conteúdo expira em X dias"
- Após expiração: bloqueia acesso offline, exige re-sync
- **Revogação:** backend define `expiresAt = now()` → próximo sync bloqueia

### 4.5 Limitações de Segurança Offline
| Risco | Mitigação |
|-------|-----------|
| Dispositivo roubado com dados offline | `flutter_secure_storage` criptografa tokens; dados sensíveis (CPF, RG) não armazenados localmente |
| Revogação não propaga offline | `expiresAt` curto (ex: 7 dias); app verifica no próximo online |
| PDFs/vouchers em disco | Armazenar em diretório privado do app (`getApplicationDocumentsDirectory`); não em storage público |
| Logout | Limpa `flutter_secure_storage` + opcionalmente `deleteDatabase()` (Drift) |
| **Não é possível:** apagar remotamente device offline | Documentar limitação; política: acesso expira em X dias |

---

## 5. Controle de Acesso do Cliente (Integração Painel ↔ Mobile)

### 5.1 Modelo de Dados (Já Existe Parcialmente)
```csharp
// TravelPackage já tem: Status (Draft, Published, Archived)
// Reservation já vincula: CustomerId + TravelPackageId
// CustomerAccount → Customer (1:1)
```

### 5.2 Novos Campos Necessários (Migração Futura)
```csharp
// TravelPackage
public DateTimeOffset? ClientAccessExpiresAt { get; set; } // expiração offline
public bool IsClientAccessEnabled { get; set; } // toggle no painel

// Reservation (ou nova entidade ClientTravelAccess)
public class ClientTravelAccess : BaseEntity {
    Guid CustomerId { get; set; }
    Guid TravelPackageId { get; set; }
    Guid? ReservationId { get; set; } // se houver reserva
    ClientAccessStatus Status { get; set; } // Active, Revoked, Expired
    DateTimeOffset GrantedAt { get; set; }
    DateTimeOffset? RevokedAt { get; set; }
    DateTimeOffset? ExpiresAt { get; set; } // para offline
    string GrantedByUserId { get; set; }
}
```

### 5.3 Painel Admin - Nova Aba "Acesso do Cliente"
- Listar viagens publicadas
- Botão "Liberar acesso para cliente" → busca cliente por email/CPF
- Define `ExpiresAt` (ex: data fim viagem + 30 dias)
- Botão "Revogar acesso" → define `RevokedAt = now()`, `ExpiresAt = now()`
- Visualizar status: `Active | Revoked | Expired`

### 5.4 API Mobile - Verificação de Acesso
```csharp
// Em TravelPackageService.GetPublishedByIdAsync
// Adicionar filtro: apenas pacotes com ClientTravelAccess ativo para o customerId
// Se não tem acesso → 404 (não expõe existência)
```

---

## 7. Riscos e Pontos de Atenção

| Risco | Probabilidade | Impacto | Mitigação |
|-------|---------------|---------|-----------|
| Dados sensíveis em dispositivo offline | Média | Alto | Não armazenar CPF/RG/passaporte local; apenas nome + token criptografado |
| Revogação não propaga offline | Alta | Médio | `expiresAt` curto (7-30 dias); verificação periódica |
| Conflito de versões (sync) | Baixa | Médio | Versionamento otimista (ETag/version); last-write-wins server-side |
| Storage local cheio (PDFs/imagens) | Média | Baixo | Limite de storage configurável; limpeza automática LRU |
| Chave de criptografia do secure storage perdida | Baixa | Alto | Flutter secure storage usa keystore/keychain do SO |
| API rate limiting no download paralelo | Baixa | Baixo | Concurrency limit (5-10 parallel); retry exponencial |
| Migração de schema local (Drift) | Média | Médio | Drift migrations versionadas; testes automatizados |

---

## 8. Decisões Arquiteturais Recomendadas

| Decisão | Justificativa | Alternativa Considerada |
|---------|---------------|------------------------|
| **Drift (SQLite) para DB local** | Type-safe, reactive, migrações versionadas, performático | Realm, ObjectBox, Hive (menos maduros no Flutter) |
| **Supabase Storage signed URLs** | Download paralelo, CDN global, expiração automática | Proxy via API (mais lento, consome bandwidth do backend) |
| **Sync baseado em versão/ETag** | Simples, confiável, suporta delta | Timestamp only (problemas com clock skew) |
| **Não criptografar DB local (apenas secure storage para tokens)** | Performance; dados não são ultra-sensíveis (nomes, datas, preços) | SQLCipher (overhead, complexidade) |
| **Não prometer wipe remoto** | Honestidade técnica; impossível sem conexão | MDM/MDM-like (fora de escopo) |
| **Separar PackageRepository de ReservationRepository** | Separação de responsabilidades; catálogo ≠ minhas viagens | Repositório único (acoplamento) |
| **Não implementar "marketplace" no mobile** | Escopo definido pelo cliente; evita scope creep | Feature flag (complexidade desnecessária) |

---

## 9. Pendências que Dependem de Confirmação do Cliente

| Item | Descrição | Decisão Necessária |
|------|-----------|-------------------|
| **Expiração padrão offline** | Quantos dias após fim da viagem/ download? | 7, 30, 60, 90 dias? |
| **Revogação imediata vs grace period** | Revogar = bloqueia no próximo sync ou avisa "acesso revogado" já offline? | Bloqueio imediato no próximo online; offline mostra aviso |
| **Multi-viagem simultânea** | Cliente pode ter múltiplas viagens ativas simultâneas? | Sim/Não (afeta UI e DB local) |
| **Push notifications** | Futuro: notificar alteração de voo, check-in, etc.? | Sim/Não (requer FCM/APNs + device tokens) |
| **Compartilhamento de viagem** | Cliente pode compartilhar viagem com acompanhantes (family sharing)? | Sim/Não (afeta modelo de acesso) |
| **Analytics offline** | Coletar métricas de uso offline (sincronizar depois)? | Sim/Não (LGPD) |
| **Backup/restore** | Permitir exportar/importar dados da viagem (troca de dispositivo)? | Sim/Não |

---

## 10. Alterações na Documentação (Realizadas)

1. **ARQUITETURA_ANALISE.md** - Este documento (criado)
2. **README.md** - Atualizar com visão dos 3 canais (pendente)
3. **docs/architecture/** - Criar pasta com decisões (ADR) (pendente)

---

## 11. Próximos Passos (Quando Autorizado)

### Fase 1 - Foundation (2-3 semanas)
1. Migração DB: `ClientTravelAccess`, `ClientAccessExpiresAt`
2. API: `GET /travel-packages/{id}/full`, `/sync-status`, `/download-urls`
3. Mobile: Drift setup + PackageRepository + SyncService skeleton
3. Painel Admin: Aba "Acesso do Cliente" (CRUD ClientTravelAccess)

### Fase 2 - Offline Core (3-4 semanas)
1. Mobile: Drift schema + migrations + PackageRepository + SyncService
2. Mobile: FileManager (download PDFs/imagens paralelos)
3. Mobile: ConnectivityMonitor + OfflineBanner UI
4. Mobile: "Baixar viagem" flow + indicador "Pronta para offline"
5. API: `/sync` incremental + `/download-urls` (signed URLs)

### Fase 3 - UI/UX Mobile (2-3 semanas)
1. Tela: Catálogo de pacotes publicados (busca, filtro)
2. Tela: Detalhe do pacote (imagem, itens, preço, datas)
3. Tela: "Minhas Viagens" (aba: Próximas / Passadas / Baixadas)
4. Tela: Detalhe da viagem baixada (offline badge, última sync)
5. Tela: Documentos/Vouchers/Itinerário (offline-first)
6. Settings: "Gerenciar armazenamento", "Limpar cache", "Logout"

### Fase 4 - Integração Painel (1-2 semanas)
1. Painel: Aba "Acesso do Cliente" por viagem
2. Painel: Associar cliente ↔ viagem + definir ExpiresAt
3. Painel: Revogar/Visualizar status
4. API: Filtro de acesso em `GetPublishedByIdAsync`

### Fase 5 - Hardening (2 semanas)
1. Testes de sync (conflito, offline→online, expiração)
2. Testes de segurança (logout, revogação, device theft)
3. Performance: download paralelo, cache, storage limits
4. Documentação técnica + runbooks

---

## 12. Conclusão

A arquitetura atual **suporta totalmente** a visão dos 3 canais com ajustes mínimos no backend (principalmente APIs de sync e controle de acesso). O maior investimento está no **mobile offline-first** (Drift + SyncService + FileManager), que é o diferencial competitivo do produto.

**Definição final documentada:**
> **Painel administrativo para gestão da LGA + aplicativo mobile de organização e consulta das viagens adquiridas, com suporte offline.**
> 
> O processo comercial continuará pelo WhatsApp e, futuramente, pelo site.
> 
> O aplicativo será o companheiro digital do viajante, reunindo tudo o que ele precisa durante a viagem, sem depender de papéis, mensagens dispersas ou conexão constante com a internet.

---

**Fim da Análise.** Nenhuma funcionalidade foi implementada. Documentação alinhada à visão oficial do cliente.