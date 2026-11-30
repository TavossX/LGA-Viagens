# Diretrizes de Marca — LGA Viagens

Este documento é a fonte de verdade para a aplicação da identidade visual da LGA Viagens no painel administrativo web e nos aplicativos Flutter. Ele cobre cores, tipografia, uso do logotipo, tokens de interface e regras de acessibilidade.

## 1. Essência da marca

A LGA Viagens é uma agência de viagens com atuação consultiva e operação próxima ao cliente. A identidade visual deve transmitir:

- **Confiança**: azul institucional profundo, contraste alto e hierarquia clara.
- **Cuidado**: superfícies claras, respiro generoso e detalhes discretos.
- **Eficiência**: componentes objetivos, estados visíveis e navegação previsível.
- **Consistência**: a mesma linguagem visual no painel web, no app e nos materiais de apoio.

O tom visual é corporativo, limpo e acolhedor. Evite excesso de cores, gradientes chamativos fora dos pontos de marca e elementos decorativos que competem com o conteúdo.

## 2. Paleta de cores

### 2.1 Azul institucional (brand)

| Token | Hex | Uso recomendado |
| --- | --- | --- |
| `brand.50` | `#EDF5FC` | Fundos de destaque suave, hover de itens, áreas informativas |
| `brand.100` | `#D9EAF8` | Bordas de destaque, divisores em blocos de marca |
| `brand.200` | `#B2D1ED` | Seleção de texto, detalhes gráficos, estados sutis |
| `brand.300` | `#7FB4E2` | Gradientes, ícones secundários, ilustrações |
| `brand.400` | `#3E8FD4` | Ícones de métricas, links em fundos claros |
| `brand.500` | `#0067C4` | Cor primária de ações, foco, item ativo, links |
| `brand.600` | `#005AAE` | Hover de botões primários, textos de destaque |
| `brand.700` | `#004A92` | Títulos sobre fundos claros, estados pressionados |
| `brand.800` | `#003B81` | Azul institucional principal, sidebar, cabeçalhos |
| `brand.900` | `#002B5F` | Fundos escuros, gradientes de login e navegação |
| `brand.950` | `#001B3D` | Profundidade máxima, fundo de sidebar e overlay |

O azul `#003B81` é a cor institucional de referência. O azul `#0067C4` é a cor de ação e destaque. O azul claro `#B2D1ED` é apoio, não deve ser usado como cor de texto sobre branco.

### 2.2 Neutros (neutral)

| Token | Hex | Uso recomendado |
| --- | --- | --- |
| `neutral.50` | `#F7F9FC` | Fundo geral do painel |
| `neutral.100` | `#EEF2F7` | Divisores de tabela, fundos de cabeçalho de tabela |
| `neutral.200` | `#DCE5F0` | Bordas padrão de cards, inputs e tabelas |
| `neutral.300` | `#C3D0E0` | Bordas em hover, placeholders mais fortes |
| `neutral.400` | `#93A5BD` | Ícones auxiliares, texto desabilitado |
| `neutral.500` | `#6B7F99` | Texto secundário, legendas, metadados |
| `neutral.600` | `#4F637D` | Texto de apoio com maior contraste |
| `neutral.700` | `#394B63` | Rótulos de formulário, texto forte secundário |
| `neutral.800` | `#25364B` | Texto principal |
| `neutral.900` | `#14243A` | Títulos e máximo contraste |
| `neutral.950` | `#0A1728` | Uso pontual em superfícies escuras |

### 2.3 Cores semânticas

| Função | Cor sugerida | Uso |
| --- | --- | --- |
| Sucesso | `green.500` / `green.50` | Confirmações, ações concluídas |
| Atenção | `orange.500` / `orange.50` | Estados que exigem atenção |
| Erro | `red.500` / `red.50` | Falhas, exclusões, validações |
| Informação | `brand.500` / `brand.50` | Dicas, destaques informativos |
| Arquivado | `purple.500` / `purple.50` | Conteúdo arquivado ou fora de operação |

Nunca use apenas a cor para comunicar um estado. Combine cor com texto, ícone ou rótulo.

### 2.4 Proporção de uso

- **60%**: neutros claros (fundos, cards, tabelas).
- **30%**: azul institucional (navegação, títulos, ações primárias).
- **10%**: azul de destaque, cores semânticas e detalhes.

## 3. Tipografia

### 3.1 Família

O sistema usa **Funnel Sans** em toda a interface, incluindo títulos, corpo, rótulos, botões, tabelas e menus. O logotipo é um asset PNG e mantém a tipografia própria da marca; não recrie a logo com Funnel Sans.

A fonte é auto-hospedada: no web os arquivos OTF ficam em `web/src/branding/Funnel/` e são declarados via `@font-face`; no Flutter ficam em `assets/fonts/` e são declarados no `pubspec.yaml`. Não há carregamento de fontes de terceiros (Google Fonts).

Fallback web: `'Funnel Sans', 'Segoe UI', system-ui, sans-serif`.

### 3.2 Pesos e uso

| Peso | Uso |
| --- | --- |
| 400 | Texto corrido, descrições, tabelas |
| 500 | Rótulos de navegação, textos de apoio |
| 600 | Botões, rótulos de formulário, ênfase |
| 700 | Títulos, cabeçalhos de tabela, destaques |
| 800 | Números de métricas e chamadas principais |

### 3.3 Hierarquia no painel

| Elemento | Tamanho | Peso | Família |
| --- | --- | --- | --- |
| Título de página | 24–30 px | 700 | Funnel Sans |
| Título de card | 18–20 px | 600–700 | Funnel Sans |
| Corpo | 14–16 px | 400 | Funnel Sans |
| Rótulo de formulário | 14 px | 600 | Funnel Sans |
| Texto auxiliar | 12–13 px | 400–500 | Funnel Sans |
| Cabeçalho de tabela | 12 px | 700 | Funnel Sans, caixa alta |

Evite blocos longos em caixa alta. Use caixa alta apenas em rótulos curtos e cabeçalhos de tabela.

## 4. Logotipo

### 4.1 Versões disponíveis

| Arquivo | Uso |
| --- | --- |
| `lga-logo-horizontal-blue.png` | Fundos claros, cabeçalhos, login em telas pequenas |
| `lga-logo-horizontal-white.png` | Fundos escuros, sidebar, login |
| `lga-logo-vertical-blue.png` | Espaços verticais, materiais de apoio |
| `lga-logo-vertical-white.png` | Fundos escuros com espaço vertical |
| `lga-mark-blue.png` | Marca isolada em fundos claros, favicon, avatar institucional |
| `lga-mark-white.png` | Marca isolada em fundos escuros, marca d'água |

Os arquivos otimizados para a web ficam em `web/public/branding/`. O favicon fica em `web/public/favicon.png`.

### 4.2 Área de proteção

Reserve ao redor do logotipo uma área livre equivalente à altura da letra “L” do logotipo. Nenhum texto, ícone ou borda deve invadir essa área.

### 4.3 Tamanhos mínimos

- Logotipo horizontal: 120 px de largura em telas digitais.
- Logotipo vertical: 96 px de largura em telas digitais.
- Marca isolada: 24 px de largura em telas digitais.
- Para impressão, mantenha no mínimo 30 mm de largura no horizontal e 25 mm no vertical.

### 4.4 Regras de uso

- Use a versão azul sobre fundos claros e a versão branca sobre fundos escuros.
- Prefira o logotipo horizontal em cabeçalhos e o vertical em materiais com pouco espaço horizontal.
- Mantenha a proporção original. Nunca estique, comprima ou rotacione o logotipo.
- Não altere as cores do logotipo, não aplique sombras, contornos ou efeitos.
- Não posicione o logotipo sobre imagens com pouco contraste. Use uma camada de proteção escura ou clara.
- Não use a marca isolada como substituta do logotipo em materiais institucionais completos.
- Não recorte, não gire e não reorganize os elementos do logotipo.

## 5. Aplicação no painel web

### 5.1 Estrutura

- `web/src/theme/index.ts`: tema Chakra com paleta, fontes, raios, sombras e estilos de componentes.
- `web/src/index.css`: estilos globais.
- `web/index.html`: título, favicon, `theme-color` e metadados. As fontes Funnel Sans são auto-hospedadas via `@font-face` em `web/src/index.css` (sem Google Fonts).
- `web/public/branding/`: logotipos e marca otimizados.
- `web/public/favicon.png`: favicon derivado da marca.

### 5.2 Tokens de interface

| Token | Valor | Uso |
| --- | --- | --- |
| Raio pequeno | `6px` | Tags, detalhes |
| Raio médio | `10px` | Botões compactos, menus |
| Raio grande | `14px` | Inputs, botões padrão |
| Raio extra grande | `18px` | Cards e blocos |
| Raio 2xl | `24px` | Cards de login e superfícies principais |
| Sombra `xs` | `0 1px 2px rgba(0, 27, 61, 0.06)` | Cabeçalhos e superfícies discretas |
| Sombra `sm` | `0 2px 8px rgba(0, 27, 61, 0.06)` | Cards padrão |
| Sombra `md` | `0 8px 24px rgba(0, 27, 61, 0.08)` | Hover de cards, menus |
| Sombra `xl` | `0 24px 64px rgba(0, 27, 61, 0.12)` | Login e overlays |

### 5.3 Componentes

- **Botões**: primário em `brand.500`, hover em `brand.600`, raio `lg`, peso 600. Ações destrutivas em `red.500`. Ações secundárias em `variant="outline"` ou `variant="ghost"`.
- **Inputs e selects**: fundo branco, borda `neutral.200`, foco em `brand.500` com anel `outline`. Rótulos em `neutral.700`, peso 600.
- **Cards**: fundo branco, borda `neutral.200`, raio `xl`, sombra `sm`. Hover apenas em cards clicáveis, com elevação discreta.
- **Tabelas**: cabeçalho em `neutral.50`, texto `neutral.500` e caixa alta. Linhas com hover `brand.50`. Bordas em `neutral.100`.
- **Badges de status**: Rascunho em cinza, Publicado em `brand`, Esgotado em laranja, Cancelado em vermelho, Arquivado em roxo. Sempre com texto.
- **Sidebar**: gradiente de `brand.950` a `brand.800`, logotipo branco, item ativo em `brand.500` com sombra azul discreta.
- **Header**: fundo branco translúcido com blur, borda inferior `neutral.200`, marca azul e título da página. Menu de usuário com avatar em `brand.500`.
- **Login**: painel esquerdo em gradiente azul com logotipo branco e marca d'água; painel direito claro com card branco, faixa superior em gradiente e formulário objetivo.

### 5.4 Responsividade

- Sidebar fixa a partir de `lg` (992 px). Em telas menores, use drawer lateral.
- Cabeçalho mantém o menu e o usuário; o logotipo horizontal aparece em telas pequenas.
- Formulários usam uma coluna em telas pequenas e duas colunas a partir de `lg`.
- Tabelas devem permitir rolagem horizontal em telas estreitas, sem comprimir colunas críticas.

## 6. Acessibilidade

- Garanta contraste mínimo de 4.5:1 para texto normal e 3:1 para textos grandes e elementos gráficos.
- Use `neutral.800` ou `neutral.900` para texto principal sobre fundos claros.
- Em fundos azuis escuros, use branco ou `whiteAlpha.800` para texto principal e `whiteAlpha.600` apenas para texto auxiliar.
- Mantenha foco visível em todos os elementos interativos. O anel de foco padrão é `0 0 0 3px rgba(0, 103, 196, 0.24)`.
- Não dependa apenas de cor para indicar status, erro ou seleção.
- Ícones devem ter rótulo acessível quando forem a única indicação de uma ação.
- Respeite a preferência de movimento reduzido em animações não essenciais.

## 7. Aplicação em Flutter

### 7.1 Assets e fontes

Copie os arquivos de `web/public/branding/` para `assets/branding/` no projeto Flutter e declare no `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/branding/lga-logo-horizontal-blue.png
    - assets/branding/lga-logo-horizontal-white.png
    - assets/branding/lga-logo-vertical-blue.png
    - assets/branding/lga-logo-vertical-white.png
    - assets/branding/lga-mark-blue.png
    - assets/branding/lga-mark-white.png
  fonts:
    - family: Funnel Sans
      fonts:
        - asset: assets/fonts/FunnelSans-Regular.otf
          weight: 400
        - asset: assets/fonts/FunnelSans-Medium.otf
          weight: 500
        - asset: assets/fonts/FunnelSans-Bold.otf
          weight: 700
        - asset: assets/fonts/FunnelSans-ExtraBold.otf
          weight: 800
```

A fonte Funnel Sans é auto-hospedada na web (via `@font-face` em `web/src/index.css`) e empacotada no Flutter em `assets/fonts/`. O peso 600 é servido pela face Bold (não há arquivo SemiBold).

### 7.2 Cores

```dart
class LgaColors {
  static const brand50 = Color(0xFFEDF5FC);
  static const brand100 = Color(0xFFD9EAF8);
  static const brand200 = Color(0xFFB2D1ED);
  static const brand300 = Color(0xFF7FB4E2);
  static const brand400 = Color(0xFF3E8FD4);
  static const brand500 = Color(0xFF0067C4);
  static const brand600 = Color(0xFF005AAE);
  static const brand700 = Color(0xFF004A92);
  static const brand800 = Color(0xFF003B81);
  static const brand900 = Color(0xFF002B5F);
  static const brand950 = Color(0xFF001B3D);

  static const neutral50 = Color(0xFFF7F9FC);
  static const neutral100 = Color(0xFFEEF2F7);
  static const neutral200 = Color(0xFFDCE5F0);
  static const neutral300 = Color(0xFFC3D0E0);
  static const neutral400 = Color(0xFF93A5BD);
  static const neutral500 = Color(0xFF6B7F99);
  static const neutral600 = Color(0xFF4F637D);
  static const neutral700 = Color(0xFF394B63);
  static const neutral800 = Color(0xFF25364B);
  static const neutral900 = Color(0xFF14243A);
  static const neutral950 = Color(0xFF0A1728);
}
```

### 7.3 ThemeData

```dart
final lgaTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: LgaColors.neutral50,
  colorScheme: const ColorScheme.light(
    primary: LgaColors.brand500,
    onPrimary: Colors.white,
    primaryContainer: LgaColors.brand50,
    onPrimaryContainer: LgaColors.brand900,
    secondary: LgaColors.brand800,
    onSecondary: Colors.white,
    surface: Colors.white,
    onSurface: LgaColors.neutral800,
    outline: LgaColors.neutral200,
    error: Color(0xFFE53E3E),
    onError: Colors.white,
  ),
  textTheme: const TextTheme(
    displaySmall: TextStyle(fontFamily: 'Funnel Sans', fontWeight: FontWeight.w700, color: LgaColors.neutral900),
    headlineMedium: TextStyle(fontFamily: 'Funnel Sans', fontWeight: FontWeight.w700, color: LgaColors.neutral900),
    titleLarge: TextStyle(fontFamily: 'Funnel Sans', fontWeight: FontWeight.w700, color: LgaColors.neutral900),
    titleMedium: TextStyle(fontFamily: 'Funnel Sans', fontWeight: FontWeight.w600, color: LgaColors.neutral800),
    bodyLarge: TextStyle(fontFamily: 'Funnel Sans', fontWeight: FontWeight.w400, color: LgaColors.neutral800),
    bodyMedium: TextStyle(fontFamily: 'Funnel Sans', fontWeight: FontWeight.w400, color: LgaColors.neutral700),
    labelLarge: TextStyle(fontFamily: 'Funnel Sans', fontWeight: FontWeight.w600, color: Colors.white),
    labelMedium: TextStyle(fontFamily: 'Funnel Sans', fontWeight: FontWeight.w600, color: LgaColors.neutral700),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: LgaColors.neutral900,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: LgaColors.neutral200),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: LgaColors.neutral200),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: LgaColors.brand500, width: 1.5),
    ),
    labelStyle: const TextStyle(
      fontFamily: 'Funnel Sans',
      fontWeight: FontWeight.w600,
      color: LgaColors.neutral700,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: LgaColors.brand500,
      foregroundColor: Colors.white,
      textStyle: const TextStyle(fontFamily: 'Funnel Sans', fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    ),
  ),
  cardTheme: CardTheme(
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: LgaColors.neutral200),
    ),
  ),
);
```

### 7.4 Componente de logotipo

```dart
class LgaLogo extends StatelessWidget {
  const LgaLogo({super.key, this.onDark = false, this.height = 32});

  final bool onDark;
  final double height;

  @override
  Widget build(BuildContext context) {
    final asset = onDark
        ? 'assets/branding/lga-logo-horizontal-white.png'
        : 'assets/branding/lga-logo-horizontal-blue.png';

    return Image.asset(asset, height: height, fit: BoxFit.contain);
  }
}
```

### 7.5 Regras específicas para Flutter

- Use `LgaLogo` em `AppBar`, drawers e telas de login; não recrie o logotipo com texto.
- Use `LgaColors` em vez de valores hexadecimais espalhados pelo código.
- Mantenha `scaffoldBackgroundColor` em `neutral50` e cards em branco.
- Use `NavigationBar` ou `NavigationRail` com indicador em `brand50`, ícone ativo em `brand500` e rótulo ativo em `brand700`.
- Em telas de login, use gradiente de `brand950` a `brand700` no painel de marca e card branco no formulário.
- Respeite a área de proteção do logotipo também no mobile.
- Em modo escuro futuro, preserve o azul institucional e valide contraste antes de publicar.

## 8. Governança

- Alterações na paleta, tipografia ou logotipo devem ser refletidas primeiro neste documento e depois em `web/src/theme/index.ts` e no tema Flutter.
- Novos componentes devem reutilizar os tokens existentes. Evite criar variações de cor sem necessidade.
- Antes de publicar, valide contraste, foco visível, responsividade e uso correto das versões do logotipo.
- Este documento deve ser revisado a cada evolução relevante da identidade visual.

Versão: 1.2 — novembro de 2026.
