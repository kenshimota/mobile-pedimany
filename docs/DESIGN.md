# Identidad visual de Pedimany

Esta guía documenta la identidad visual de **Pedimany**, la app móvil de
administración de tiendas de manicura (agenda, clientas, manicuristas por
tienda y control de cobro de servicios).

Es una **adaptación original para Pedimany** inspirada en la filosofía del
`DESIGN.md` de referencia de *Drotafarma × Catppuccin* (un chat con IA de una
droguería): sello circular con anillo navy, ilustración azul, blanco y tonos
cálidos de piel. **No es una copia**: no reutiliza su mascota, ilustración,
wordmark ni componentes de chat (burbujas de conversación, badge `HARNESS`,
panel de login). Catppuccin queda solo como referencia neutra documentada, no
como fuente de azules o verdes de marca. El verde nunca es color de marca.

## 1. Logo

### Concepto

Sello circular con anillo exterior navy (`#2A2866`), campo interior cálido muy
suave (`#FDF4EF`) y una ilustración limpia de manicura: mano estilizada con
uñas esmaltadas en azul (`#2772AF`), tonos de piel (`#F7D1BB`), brillos
blancos (`#FFFFFF`) y trazo tinta (`#1E2634`), acompañada de un frasco de
esmalte. El sello no contiene texto.

Los SVG fuente son originales y viven en `assets/brand/source/`:

- `pedimany-logo.svg`: sello principal.
- `pedimany-logo-dark.svg`: sello con plato blanco detrás.
- `pedimany-icon.svg`: icono simplificado con anillo engrosado y fondo opaco.

Se rasterizan de forma reproducible con `tool/generate_brand_assets.sh`
(Google Chrome/Chromium headless + ImageMagick). No se usan recursos de
terceros.

### Assets publicados

| Archivo | Tamaño | Formato | Uso |
| --- | --- | --- | --- |
| `assets/brand/pedimany-logo.png` | 512×512 | PNG RGBA transparente, ~5% padding | Fondos claros (`bg`, `surface`, `warmSoft`) |
| `assets/brand/pedimany-logo-dark.png` | 512×512 | PNG RGBA con plato blanco | Fondos navy u oscuros |
| `assets/brand/pedimany-icon.png` | 1024×1024 | PNG opaco sin alfa | Icono de lanzador y tamaños pequeños |

El icono simplificado alimenta los `mipmap-*` de Android (48–192 px) y todos
los tamaños de `AppIcon.appiconset` de iOS (20–1024 px, incluido 1024×1024 sin
transparencia para App Store). Las etiquetas visibles de la app son `Pedimany`
(`android:label`, `CFBundleDisplayName`, `CFBundleName`); el application ID de
Android `com.kenshimota.mobile_pedimany` y el bundle ID de iOS
`com.kenshimota.mobilePedimany` no cambian.

### Variantes y tamaños

- **Logo completo (`standard`)**: mínimo 32 px de alto/ancho en pantalla.
  Tamaños recomendados: `32` compacto (barras), `40` normal (encabezados y
  tarjetas), `64` en hero o bienvenida.
- **Logo sobre oscuro (`dark`)**: obligatorio sobre navy (`navy`,
  `navyStrong`) o fondos oscuros; el plato blanco separa el anillo navy.
- **Icono simplificado**: para lanzador, notificaciones o espacios menores de
  32 px; no se usa como sustituto del logo completo en cabeceras.
- **Área de respeto**: dejar libre alrededor del sello al menos el 25% del
  diámetro mostrado (1/4 del lado) en los cuatro lados; nunca menos que el
  grosor del anillo (≈4% del diámetro). El asset ya incluye ~5% de padding
  interno, que no sustituye el área de respeto del layout.
- **Proporción**: siempre 1:1 con `BoxFit.contain`; no estirar ni recortar.

### Usos prohibidos

- Recolorear, teñir, aplicar filtros o cambiar la opacidad del logo.
- Deformar, rotar, recortar o eliminar el anillo navy.
- Usar la variante `standard` sobre fondos navy/oscuros o quitar el plato
  blanco de la variante `dark`.
- Añadir textos, sombras, contornos, degradados o efectos dentro del sello.
- Usar el logo como fondo decorativo repetido o como textura.
- Usar rosa, `success` verde u otros colores ajenos como color de marca.
- Reutilizar ilustraciones o componentes de Drotafarma.

## 2. Paleta y tokens

La fuente de verdad en Flutter es `lib/theme/brand_colors.dart`
(`BrandColors`); el esquema y la tipografía se construyen en
`lib/theme/brand_scheme.dart` y los componentes en `lib/theme/app_theme.dart`.

### Tokens de marca

| Token Flutter | Hex | Rol |
| --- | --- | --- |
| `BrandColors.navy` | `#2A2866` | Marca, CTA primario, anillo, títulos |
| `BrandColors.navyStrong` | `#1F1D4D` | Hover/pulsado de CTA, fondos profundos |
| `BrandColors.blue` | `#2772AF` | Ilustración, enlaces, iconos |
| `BrandColors.ice` | `#DAE5EF` | Contenedores suaves, borde de tarjetas |
| `BrandColors.veil` | `#BCCDDC` | Divisores, estados deshabilitados, bordes decorativos |
| `BrandColors.ink` | `#1E2634` | Texto principal y trazo de ilustración |
| `BrandColors.warm` | `#F7D1BB` | Piel de la ilustración, acento cálido y foco sobre navy |
| `BrandColors.warmSoft` | `#FDF4EF` | Fondos cálidos suaves, campo del sello |
| `BrandColors.plate` | `#FFFFFF` | Texto sobre navy, plato del logo, tarjetas |
| `BrandColors.bg` | `#F8FBFD` | Fondo general de la app |
| `BrandColors.surface` | `#FFFFFF` | AppBar, tarjetas, inputs |
| `BrandColors.textSecondary` | `#4E5669` | Texto secundario, hints, bordes de inputs |
| `BrandColors.success` | `#2D9564` | Solo estado de éxito |
| `BrandColors.warning` | `#B47122` | Solo avisos/atención |
| `BrandColors.error` | `#9E1B3C` | Solo errores |

`success` nunca se usa como marca ni como CTA; `warning` y `error` no se usan
como decoración. Catppuccin no se importa como paleta.

### Tokens de tema y foco

- `AppTheme.light`: `ThemeData` Material 3 claro con `BrandScheme.light`.
- `AppTheme.focusRingWidth = 3` y `AppTheme.focusRingOffset = 4`.
- `AppTheme.focusRingColor = BrandColors.navy` (superficies claras).
- `AppTheme.focusRingOnNavyColor = BrandColors.warm` (superficies navy).

### Aplicación por componente

- **Scaffold**: fondo `bg`; `surface` para barras y tarjetas.
- **AppBar**: fondo `surface`, título `navy` en negrita, iconos `blue`, sin
  elevación ni tinte.
- **Botón primario (`FilledButton`/`ElevatedButton`)**: fondo `navy` y texto
  `plate`; hover, pulsado y foco pasan a `navyStrong`; deshabilitado `veil`
  con texto `textSecondary`; overlay de foco `warm`; radio 12; alto mínimo 48.
- **Botón secundario (`OutlinedButton`)**: fondo `surface`, texto `navy`,
  borde `textSecondary` 1,5 px; foco con borde `navy` de 3 px.
- **Botones de texto/enlaces**: texto `blue`; hover/pulsado con overlay
  `ice`; pulsado `navyStrong`; alto mínimo 48.
- **Inputs**: relleno `surface`, borde `textSecondary` 1,2 px, foco `navy` de
  3 px, error `error`; labels/hints `textSecondary`; iconos `blue`.
- **Tarjetas**: `surface`, elevación 0, radio 16 y borde `ice` de 1 px.
- **Indicadores semánticos**: icono o etiqueta con `success`, `warning` o
  `error`; no sustituyen al texto `ink`/`navy`.

## 3. Widget de logo y accesibilidad

`BrandLogo` (`lib/widgets/brand_logo.dart`) es el único widget para mostrar
el sello:

- `variant`: `BrandLogoVariant.standard` (assets claros) o `dark` (fondos
  navy/oscuros).
- `size`: `BrandLogo.compactSize` (32) o `BrandLogo.normalSize` (40); acepta
  otros tamaños positivos.
- Renderiza `Image.asset` con `width == height`, `BoxFit.contain`,
  `filterQuality: medium` y sin color ni `ColorFiltered`; nunca recolorea.
- `decorative: true` usa `ExcludeSemantics` cuando el wordmark visible
  `Pedimany` ya comunica la marca (AppBar, hero). Por defecto expone
  `Semantics(image: true, label: 'Pedimany')` (o `semanticLabel`), con la
  imagen excluida para no duplicar anuncios.

Buenas prácticas: tocar objetivos mínimos de 48×48 dp, foco visible con los
tokens anteriores, no comunicar estados solo por color (acompañar con icono o
texto), mantener el wordmark como texto real y no como imagen.

### Contrastes WCAG verificados

Ratios calculados con luminancia relativa sRGB (WCAG 2.1) sobre los hex de
`BrandColors`.

| Combinación | Ratio | Resultado |
| --- | --- | --- |
| `ink` sobre `plate` | 15,19:1 | AAA |
| `ink` sobre `bg` | 14,62:1 | AAA |
| `ink` sobre `warmSoft` | 14,01:1 | AAA |
| `ink` sobre `ice` / `warm` | 11,89:1 / 10,70:1 | AAA |
| `textSecondary` sobre `plate` | 7,35:1 | AAA |
| `textSecondary` sobre `bg` | 7,07:1 | AAA |
| `textSecondary` sobre `warmSoft` | 6,77:1 | AA |
| `navy` sobre `plate` / `bg` | 13,18:1 / 12,68:1 | AAA |
| `navy` sobre `warmSoft` / `ice` | 12,15:1 / 10,31:1 | AAA |
| `plate` sobre `navy` | 13,18:1 | AAA |
| `plate` sobre `navyStrong` | 15,66:1 | AAA |
| `plate` sobre `blue` | 5,11:1 | AA |
| `plate` sobre `error` | 7,85:1 | AAA |
| `ice` sobre `navy` / `navyStrong` | 10,31:1 / 12,25:1 | AAA |
| `warm` sobre `navy` / `navyStrong` | 9,28:1 / 11,03:1 | AAA |
| `blue` sobre `plate` / `bg` | 5,11:1 / 4,91:1 | AA |
| `blue` sobre `warmSoft` | 4,71:1 | AA |
| `blue` sobre `ice` | 4,00:1 | Solo texto grande/iconos (≥3:1); evitar cuerpo |
| `error` sobre `plate` / `warmSoft` | 7,85:1 / 7,24:1 | AAA |
| `success` sobre `plate` | 3,75:1 | Solo texto grande/iconos (≥3:1) |
| `warning` sobre `plate` | 3,94:1 | Solo texto grande/iconos (≥3:1) |
| `veil` sobre `plate` | 1,63:1 | Solo decorativo; no usar como único indicador |
| `ice` sobre `plate` | 1,28:1 | Solo decorativo (bordes de tarjeta) |

Reglas derivadas: texto corrido siempre en `ink`, `navy` o `textSecondary`
sobre superficies claras; sobre navy usar `plate`, `ice`, `warm` o `white`.
`success` y `warning` acompañan con icono/etiqueta y texto `ink`, nunca como
texto pequeño. Los bordes interactivos usan `textSecondary` y el foco `navy`;
`ice`/`veil` quedan para bordes decorativos o estados deshabilitados.
