# PinApp Challenge — Posts

Aplicación Flutter que muestra un listado de posts obtenidos desde una API pública, permite
buscarlos/filtrarlos, abrir el detalle completo de un post con sus comentarios, y marcarle
"like" — con el estado de like sincronizado reactivamente entre el listado y la pantalla de
detalle.

Desarrollada como desafío técnico para **PinApp** (Mobile Developer Flutter).

## Descripción general

- **Listado de posts** — obtenido desde [JSONPlaceholder](https://jsonplaceholder.typicode.com),
  con un buscador que filtra por título/cuerpo en tiempo real.
- **Detalle de post** — título y cuerpo completos, autor, y un botón de like que se mantiene
  sincronizado con el listado (mismo estado subyacente, sin necesidad de refrescar
  manualmente).
- **Comentarios** — se cargan en la pantalla de detalle a través de un **puente nativo**
  (`MethodChannel`): el llamado HTTP y el parseo del JSON se realizan en **Kotlin** en Android y
  en **Swift** en iOS, nunca en Dart. Flutter solo recibe datos ya estructurados (o un error
  tipado) a través del canal.

## Endpoints

| Dato | Endpoint | Llamado desde |
|---|---|---|
| Posts | `GET https://jsonplaceholder.typicode.com/posts` | Flutter (`Dio`) |
| Comentarios | `GET https://jsonplaceholder.typicode.com/comments?postId={id}` | Nativo (Kotlin `HttpURLConnection` / Swift `URLSession`) |

## Arquitectura

El proyecto sigue **Feature-First + Clean Architecture**, con una regla de dependencia
unidireccional estricta por feature: `presentation → domain → data`. El manejo de estado usa
exclusivamente **Cubits** de `flutter_bloc` — sin `Bloc`/eventos, sin generación de código
(`build_runner`, `freezed`, `json_serializable`); todo (modelos, DI, serialización) está escrito
a mano.

```
lib/
├── app.dart                     # Widget raíz (MaterialApp), theme + punto de entrada de DI
├── main.dart                    # Crea la instancia compartida de Dio y corre la app
├── core/
│   ├── network/                 # DioClient factory + excepciones tipadas (Network/Server/Parse)
│   ├── theme/                   # AppTheme
│   └── widgets/                 # Widgets genéricos reutilizables (barrel, vacío por ahora)
└── features/
    └── posts/
        ├── data/
        │   ├── datasources/     # PostsRemoteDatasource (Dio) + CommentsNativeDatasource (MethodChannel)
        │   └── repositories/    # PostRepositoryImpl, CommentsRepositoryImpl
        ├── domain/
        │   ├── entities/        # Post, Comment (Dart puro, Equatable)
        │   ├── repositories/    # Contratos abstractos
        │   └── usecases/        # GetPosts, SearchPosts, TogglePostLike, GetComments
        └── presentation/
            ├── controllers/     # PostListCubit/State, CommentsCubit/State
            └── widgets/         # PostListPage/View/Item, PostDetailPage/View, CommentsSection
```

Decisiones de diseño clave:

- **Una única instancia de `PostListCubit` compartida entre el listado y el detalle.** La
  pantalla de detalle nunca crea su propio estado de post/like — se provee mediante
  `BlocProvider.value` desde la ruta que la navega. Marcar "like" en cualquiera de las dos
  pantallas actualiza el mismo estado, manteniéndolas sincronizadas sin plumbing adicional.
- **`CommentsCubit` acotado a la pantalla.** A diferencia del estado de post compartido, los
  comentarios son un recurso asíncrono independiente por post — se crea un `CommentsCubit` nuevo
  por cada `PostDetailPage` y se descarta automáticamente al volver atrás.
- **Solo la capa de datos toca I/O.** `domain/` no tiene ningún import de Flutter/`dio`/platform
  channels; `presentation/` nunca importa un datasource o una implementación de repositorio
  directamente.
- **Mapeo de errores tipado.** `NetworkException` / `ServerException` / `ParseException`
  (`lib/core/network/network_exceptions.dart`) son el único vocabulario de errores usado tanto
  por el datasource de posts (basado en `Dio`) como por el datasource nativo de comentarios — los
  códigos de `PlatformException` (`NETWORK_ERROR` / `SERVER_ERROR` / `PARSE_ERROR`) provenientes
  de Kotlin/Swift se mapean 1 a 1 sobre ellas.

## Puente nativo de comentarios

- **Nombre del canal:** `com.example.pinapp_challenge/comments`
- **Método:** `getComments`, argumento `{"postId": <int>}`
- **Android** — `android/app/src/main/kotlin/com/example/pinapp_challenge/MainActivity.kt`:
  registra el canal en `configureFlutterEngine`, obtiene los comentarios en un `Thread` en
  segundo plano usando `HttpURLConnection`, parsea la respuesta con `org.json` (sin dependencia
  adicional de Gradle), y devuelve el resultado en el hilo principal vía
  `Handler(Looper.getMainLooper())`.
- **iOS** — `ios/Runner/AppDelegate.swift`: registra el canal a través del registrar de plugins de
  la app, obtiene los comentarios con `URLSession`, parsea con `JSONSerialization` (sin
  dependencia adicional de CocoaPods).
- Ambas plataformas devuelven únicamente tipos `List`/`Map`/`String`/`Int` (los tipos estándar del
  codec del method channel) y reportan fallas con uno de estos códigos: `NETWORK_ERROR`,
  `SERVER_ERROR` o `PARSE_ERROR`.

## Cómo correrlo

### Requisitos previos

- Flutter 3.44.x (Dart ^3.12.1) — ver `environment.sdk` en `pubspec.yaml`
- Android Studio/SDK para Android, Xcode para iOS

### Ejecutar

```bash
flutter pub get
flutter run
```

### Quality gate

```bash
flutter analyze   # cero warnings (very_good_analysis)
flutter test       # tests unitarios + de widgets + integración
flutter test --coverage   # genera coverage/lcov.info
```

## Dependencias

| Paquete | Propósito |
|---|---|
| [`dio`](https://pub.dev/packages/dio) | Cliente HTTP para el endpoint de posts (instancia única compartida, inyectada) |
| [`equatable`](https://pub.dev/packages/equatable) | Igualdad por valor para entidades/DTOs/states |
| [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) | Manejo de estado basado en Cubits |
| [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) | Set de íconos estilo iOS |
| [`very_good_analysis`](https://pub.dev/packages/very_good_analysis) *(dev)* | Reglas de lint estrictas (política de cero warnings) |
| [`bloc_test`](https://pub.dev/packages/bloc_test) *(dev)* | Testing de transiciones de estado de Cubits |
| [`mocktail`](https://pub.dev/packages/mocktail) *(dev)* | Mocking para tests unitarios (sin generación de código) |

## Testing

75 tests que cubren todas las capas, usando `flutter_test`, `bloc_test` y `mocktail` (sin
instanciar repositorios/datasources reales en los tests):

- **Data** — mapeo de éxito/error en los datasources (incluyendo un `MethodChannel` mockeado
  para comentarios), mapeo DTO→entidad y propagación de excepciones en los repositorios.
- **Domain** — delegación de los usecases y propagación de fallas.
- **Presentation** — cada transición de estado de los Cubits (`blocTest`), renderizado de
  widgets para cada estado (loading/success/empty/failure), y un test de navegación de punta a
  punta: listado → tap → detalle (carga de post + comentarios) → togglear like → volver atrás →
  el listado refleja el like actualizado.

Cobertura de líneas actual: **~97%** (`flutter test --coverage`).

## Limitaciones conocidas

- El puente nativo de iOS (`AppDelegate.swift`) fue escrito y revisado cuidadosamente, pero no
  pudo compilarse ni correrse en esta máquina (no hay toolchain de macOS/Xcode disponible). El
  lado Android se verificó con un `flutter build apk --debug` real. Se recomienda hacer una
  verificación de build/run en una Mac antes de considerar iOS totalmente validado — el desafío
  técnico permite explícitamente esta situación (`"Si el candidato no cuenta con las
  herramientas para compilar la app en alguna de las plataformas, puede igualmente implementar
  la funcionalidad y dejarla disponible en el código..."`).
- Sin posteo/edición/paginación de comentarios ni persistencia offline — fuera de alcance según
  el desafío.
- La carpeta `spec/` contiene todo el historial de Spec-Driven Development (spec/plan/tasks por
  feature) con el que se construyó este proyecto, por si se quiere más detalle de implementación
  que el de este README.
