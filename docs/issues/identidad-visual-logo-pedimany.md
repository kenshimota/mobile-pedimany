---
title: Logo e identidad visual de Pedimany para la app de administración de tiendas de manicura
status: to-do
labels: [to-do]
area: mobile
issue: 1
url: https://github.com/kenshimota/mobile-pedimany/issues/1
---

> Issue en GitHub: [#1](https://github.com/kenshimota/mobile-pedimany/issues/1)

## Contexto

La app móvil `mobile-pedimany` es un panel de administración para tiendas de
manicura: agenda citas, gestiona clientas y manicuristas por tienda y controla
servicios emitidos y su estado de cobro. Hoy el proyecto es solo un scaffold
Flutter: `lib/main.dart` usa `ColorScheme.fromSeed(seedColor: Colors.pink)`, no
tiene assets de marca y los iconos de Android/iOS son los genéricos de Flutter.

La guía `DESIGN.md` de referencia pertenece a **Drotafarma × Catppuccin**, un
chat con IA de una droguería. Su filosofía visual (sello circular con anillo
navy, ilustración en azul, blanco y tonos cálidos de piel, y Catppuccin solo
como base neutra) sirve como inspiración, pero no debe copiarse su contenido,
su mascota/ilustración, su wordmark ni componentes propios de chat (burbujas de
usuario, badge `HARNESS`, panel de login). La marca resultante debe ser
**Pedimany**, original y orientada a la administración de tiendas de manicura.

No existe todavía `DESIGN.md` ni carpeta de assets en este repositorio.

## Cambios propuestos en la app

### 1. Logo y assets de marca de Pedimany

- Diseñar un logo original para Pedimany con el lenguaje de la guía adaptado:
  sello circular, anillo exterior navy (`#2A2866`), ilustración en azul
  (`#2772AF`), blanco (`#FFFFFF`) y tonos cálidos de piel (`#F7D1BB`), con
  motivo de manicura (por ejemplo mano con uña esmaltada o frasco de esmalte)
  y trazo limpio, clínico y cálido. No reutilizar la ilustración de Drotafarma.
- Generar los assets en `assets/brand/` con ImageMagick u otra herramienta
  reproducible:
  - logo principal 512×512 PNG RGBA transparente, 1:1, ~5% de padding;
  - variante para fondos oscuros/navy con plato blanco detrás;
  - icono simplificado con anillo engrosado para lanzador de app;
  - iconos de Android (legacy y adaptive si aplica) e iOS en todos los tamaños
    del catálogo `AppIcon.appiconset`.
- Registrar `assets/brand/` en `pubspec.yaml` y cambiar las etiquetas visibles
  de plataforma de `mobile_pedimany` a `Pedimany` (Android label e iOS
  `CFBundleDisplayName`/`CFBundleName`), sin tocar el application ID/bundle ID.
- Documentar la guía adaptada en `docs/DESIGN.md`: paleta y tokens, reglas de
  uso del logo, tamaños mínimos (32 px para logo completo; icono simplificado
  por debajo), área de respeto, usos prohibidos y contrastes WCAG verificados.

### 2. Tema y branding en Flutter

- Crear una capa de tokens de marca (por ejemplo `lib/theme/brand_colors.dart`
  y `lib/theme/app_theme.dart`) con los colores adaptados de la guía:
  `navy #2A2866`, `navyStrong #1F1D4D`, `blue #2772AF`, `ice #DAE5EF`,
  `veil #BCCDDC`, `ink #1E2634`, `warm #F7D1BB`, `warmSoft #FDF4EF`,
  `plate #FFFFFF`, `bg #F8FBFD`, `surface #FFFFFF`, más semánticos de éxito
  (`#2D9564`), aviso (`#B47122`) y error (`#9E1B3C`).
- Sustituir el `ColorScheme.fromSeed(Colors.pink)` por un `ThemeData` Material 3
  basado en esos tokens: CTA primario navy con texto blanco, hover/active navy
  strong, enlaces e iconos azules, superficies claras `#F8FBFD`/`#FFFFFF`,
  tarjetas con borde `ice`, foco visible navy de 3 px con offset de 4 px y
  variante de foco `warm` sobre superficies navy.
- Mantener Catppuccin únicamente como referencia neutra documentada, no como
  fuente de azules ni verdes de marca. El verde no es color de marca.
- Crear un widget reutilizable de logo (`lib/widgets/brand_logo.dart`) con
  variantes claro/oscuro y tamaños compactos (32/40 px), sin estirar ni
  recolorear el asset, con texto alternativo decorativo y nombre accesible en
  el wrapper (`Semantics`/`excludeFromSemantics` según corresponda).
- Actualizar `HomeScreen`/`AppBar` para mostrar el logo y el wordmark
  `Pedimany` con copy de administración de tiendas de manicura, retirando el
  placeholder rosa. No implementar aquí pantallas funcionales de agenda,
  clientas o cobros; este issue es de identidad visual y base de tema.

### 3. Pruebas y verificación

- Añadir o actualizar pruebas de widget que verifiquen el tema de marca, la
  presencia del logo/wordmark y el nombre accesible.
- Ejecutar `flutter pub get`, `flutter analyze`, `flutter test` y
  `dart format --output=none --set-exit-if-changed lib test`.
- Cumplir las convenciones de `AGENTS.md`: archivos ≤ 300 líneas, funciones
  ≤ 100 líneas y doc comments `///` en toda función no closure.

## Criterios de aceptación

- [ ] Existe un logo original de Pedimany (sello circular con anillo navy y
      motivo de manicura) en `assets/brand/`, con versión transparente 512×512 y
      versión con plato blanco para fondos oscuros.
- [ ] Los iconos de lanzador de Android e iOS usan el icono simplificado de
      Pedimany y las etiquetas visibles de la app dicen `Pedimany`.
- [ ] `docs/DESIGN.md` documenta paleta, tokens, uso del logo, tamaños, área de
      respeto, usos prohibidos y contrastes; deja claro que es una adaptación
      para Pedimany y no una copia de Drotafarma.
- [ ] `lib/main.dart` usa el tema de marca y ya no usa `Colors.pink` ni el seed
      rosa; la pantalla inicial muestra el logo y el wordmark `Pedimany`.
- [ ] El widget de logo respeta proporciones, no recolorea el asset y expone el
      nombre accesible correctamente.
- [ ] `flutter analyze`, `flutter test` y la verificación de formato pasan.
- [ ] Ningún archivo `*.dart` supera 300 líneas ni ninguna función 100 líneas.

## Consideraciones de seguridad

- Los assets deben ser originales o tener licencia compatible con el proyecto;
  no descargar recursos de terceros sin licencia ni incluir credenciales.
- No hay cambios de API, autenticación ni almacenamiento de tokens en este
  issue. No introducir secretos ni datos reales de clientas en assets, textos
  de prueba o capturas.
- Validar cualquier entrada si se añade un generador/script de assets; no
  confiar en rutas o parámetros externos.
- Mantener el application ID `com.kenshimota.mobile_pedimany` y el bundle ID
  existentes para no romper la configuración de API ni las credenciales de
  firma.

## Dependencias y bloqueos

- Sin bloqueos funcionales. No hay servicios emitidos pendientes de cobro
  relacionados con este cambio.
- Requiere que el usuario lea este issue y confirme explícitamente que autoriza
  comenzar antes de pasar al flujo de desarrollo.
