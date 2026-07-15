# 🤖 Misión

_Define la razón de ser del proyecto. Es la referencia que decide si una feature "encaja" o no._

## Qué construimos

Una aplicación móvil fluida y robusta utilizando Flutter que consume y muestra publicaciones interactivas, permitiendo realizar búsquedas dinámicas y ver comentarios en tiempo real[cite: 2]. Demuestra destreza técnica integrando flujos de datos multiplataforma tanto en Flutter como a través de canales nativos (Kotlin/Swift)[cite: 2].

Las piezas principales de la aplicación son:

1. **Listado de Posts** — Muestra las publicaciones obtenidas del backend con soporte de búsqueda/filtrado y reflejo de estados interactivos (como "likes")[cite: 2].
2. **Detalle del Post** — Visualiza la información expandida del post seleccionado y permite al usuario interactuar marcando "me gusta"[cite: 2].
3. **Integración Nativa de Comentarios** — Obtiene y procesa la lista de comentarios de cada post delegando la petición de red a las plataformas nativas mediante Method Channels[cite: 2].

## Para quién

- **Equipo de Evaluación (PinApp):** Busca validar conocimientos avanzados de arquitectura, Flutter, patrones de diseño, testing y comunicación con código nativo (Kotlin/Swift)[cite: 2].
- **Usuario Final:** Busca una interfaz móvil rápida, intuitiva y con transiciones limpias para consumir contenido escrito.

## Principios

- **Arquitectura Impecable** — Implementación estricta de Clean Architecture y Feature-First para garantizar la mantenibilidad y modularidad del software[cite: 1].
- **Cero Dependencia de Magic Generators** — No utilizar herramientas de generación de código (`build_runner`, `freezed`, etc.), manteniendo el control absoluto de cada línea escrita[cite: 1].
- **Rigor en la Integración Nativa** — El puente de comunicación (Method Channels) entre Flutter y el código nativo (Kotlin/Swift) debe ser limpio, seguro y tolerante a fallos[cite: 2].
- **Calidad de Código Validada** — Cada capa, flujo y widget clave debe estar respaldado por una suite de pruebas automatizadas sólida[cite: 1].

## Qué NO es

- **Un cliente de red unificado en Flutter** — El fetch de comentarios deliberadamente *no* debe hacerse en Dart[cite: 2].
- **Una red social de producción masiva** — No cuenta con autenticación real, persistencia de datos local compleja en base de datos (SQLite/Hive), ni sincronización en la nube.
- **Un lienzo para dependencias excesivas** — Se evita el uso indiscriminado de paquetes de terceros; se prefiere el desarrollo nativo y artesanal[cite: 1].