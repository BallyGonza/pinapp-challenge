# Tech stack y convenciones

_Cómo está construido el proyecto y las reglas que todo el código debe respetar. Es la referencia técnica que ningún plan de feature debería contradecir[cite: 5]._

## Tecnologías

- **Lenguaje:** Dart (estable, tipado estricto)[cite: 1] y plataformas nativas con Kotlin (Android) y Swift (iOS)[cite: 2].
- **Framework / runtime:** Flutter (última versión estable)[cite: 1].
- **Manejo de Estado:** `flutter_bloc` (Cubits por defecto)[cite: 1].
- **Cliente HTTP:** `Dio` (configurado en la capa `core` e inyectado)[cite: 1].
- **Linter:** `very_good_analysis` (cero advertencias toleradas)[cite: 1].
- **Tests:** `bloc_test` + `mocktail` + `flutter_test`[cite: 1].

## Archivos / módulos clave

- `lib/core/` — Utilidades compartidas, cliente de red (`Dio`), tema visual y widgets genéricos reutilizables[cite: 1].
- `lib/features/` — Estructura modular dividida por características (Feature-First)[cite: 1].
- `android/app/src/main/kotlin/.../MainActivity.kt` — Implementación del Method Channel para invocar la API de comentarios de forma nativa en Android utilizando Kotlin[cite: 2].
- `ios/Runner/AppDelegate.swift` — Implementación del Method Channel para invocar la API de comentarios de forma nativa en iOS utilizando Swift[cite: 2].

## Comandos

- `flutter analyze` — Ejecuta el análisis estático de código para garantizar la ausencia de advertencias del linter[cite: 1].
- `flutter test` — Ejecuta la suite completa de pruebas unitarias y de widgets[cite: 1].
- `flutter run` — Arranca el entorno de desarrollo local.

## Modelo de datos / dominio

- **Post (`Entity`)** — Representa una publicación. Campos: `id`, `userId`, `title`, `body`, `isLiked` (booleano mutable o reactivo para manejar el estado visual en memoria)[cite: 1, 2].
- **Comment (`Entity`)** — Representa un comentario de un post específico. Campos: `id`, `postId`, `name`, `email`, `body`[cite: 1, 2].

## Convenciones

- **Arquitectura Limpia y Modular:** Cada módulo dentro de `features/` se divide estrictamente en las capas de `presentation/`, `domain/` y `data/`[cite: 1].
- **Sin Generadores de Código:** No se permite el uso de `build_runner`, `freezed` ni `json_serializable`[cite: 1]. Los mapeos `fromJson`, `toJson` y las propiedades estructurales de `Equatable` se escriben a mano[cite: 1].
- **Cero Lógica en UI:** Los widgets de presentación solo renderizan el estado provisto por sus respectivos Cubits[cite: 1]. No se permiten condicionales complejos de negocio en la UI[cite: 1].
- **Method Channels Seguros:** Las llamadas de red para los comentarios en Kotlin y Swift deben realizarse de manera nativa y canalizarse con control estricto de errores (`PlatformException` en Dart)[cite: 2].
- **Idioma del Código:** El código, las pruebas, los comentarios y la documentación interna se redactan exclusivamente en inglés[cite: 1].

## Estilo visual

- **Diseño Limpio:** Uso de componentes estandarizados basados en Material Design de forma adaptativa.
- **Widgets Reutilizables:** Antes de crear una interfaz personalizada, se debe verificar el directorio `core/widgets/` para asegurar la coherencia estética[cite: 1].

## Límites duros

- **Inyección Obligatoria:** Las dependencias externas de red (`Dio`) o repositorios deben inyectarse mediante parámetros de constructor; nunca instanciarse inline[cite: 1].
- **No omitir capas:** Bajo ninguna circunstancia un controlador (Cubit) llamará directamente a una fuente de datos o cliente de red sin pasar por su caso de uso y repositorio[cite: 1].
- **No añadir paquetes sin autorización:** Se prohíbe el uso de librerías de generación de código o dependencias innecesarias que comprometan la arquitectura artesanal descrita en las reglas del proyecto[cite: 1].