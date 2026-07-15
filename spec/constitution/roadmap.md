# Roadmap

_Orden y estado de las features. Es la vista de "qué hay hecho, qué toca ahora y qué viene". Cada entrada apunta a su carpeta en `features/`[cite: 4]._

## Hecho ✅

1. **000 · core-setup** — Configuración de la base estructural del proyecto. Integración de la guía de linter `very_good_analysis`, arquitectura de carpetas (`core/` y estructura de `features/`), inyección de dependencias base y cliente `Dio` unificado[cite: 1].

2. **001 · post-list** — Listado principal de posts consumiendo de `/posts`[cite: 2]. Incluye buscador de filtrado dinámico, estado "like" reactivo en memoria, y tests para cada capa (Data, Domain, Presentation)[cite: 1, 2].

3. **002 · post-detail-comments** — Pantalla de detalle del post seleccionado que visualiza la información completa, permite marcar "me gusta" (sincronizado reactivamente con el listado mediante el mismo `PostListCubit`), y muestra los comentarios del post obtenidos mediante el canal nativo (Method Channels + Kotlin/Swift, sin `Dio` ni HTTP client en Dart)[cite: 2]. Se combinaron en una sola feature porque los comentarios solo existen dentro de la pantalla de detalle — evita construir un placeholder descartable y diseña el puente nativo directamente contra la pantalla real. `flutter analyze` sin warnings, `flutter test` en verde (61 tests), y build de APK de debug verificado.

## Siguiente 🔜

## Backlog / ideas 💡

- **003 · ui-polish-animations** — Transiciones visuales enriquecidas y animaciones Hero al navegar entre la lista y la pantalla de detalle para elevar el UX.

> Cada feature nueva se crea como `features/NNN-nombre-feature/` con `spec.md`, `plan.md` y `tasks.md` antes de tocar código[cite: 4].
