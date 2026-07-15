# Desafío Técnico Mobile — PinApp

Este proyecto es una aplicación móvil desarrollada en Flutter (Android/iOS) que consume y visualiza posts informativos, permitiendo realizar búsquedas dinámicas y ver comentarios asociados en tiempo real[cite: 2]. Para maximizar el rigor técnico, la obtención de comentarios se delega por completo a las plataformas nativas utilizando **Method Channels** (Swift para iOS y Kotlin para Android)[cite: 2].

El desarrollo de este proyecto se rige estrictamente por **SDD (Spec Driven Development)**: primero se define la especificación, luego el plan de implementación, se desglosan las tareas en checklists, y solo entonces se escribe el código.

---

## 🏗️ Estructura del Proyecto (SDD)

El diseño conceptual, técnico y de producto está documentado bajo la siguiente estructura de especificaciones:

```text
spec/
├── constitution/            # Reglas estables y directrices del proyecto
│   ├── mission.md           # Qué construimos, para quién y principios clave[cite: 3]
│   ├── tech-stack.md        # Tecnologías, arquitectura y límites duros[cite: 1, 5]
│   └── roadmap.md           # Estado actual y orden de las features[cite: 4]
└── features/                # Ciclo de vida por cada característica
    ├── 001-post-list/
    │   ├── spec.md          # Qué hace el listado y criterios de aceptación[cite: 2]
    │   ├── plan.md          # Enfoque técnico (Cubit, Repositorio, UI)
    │   └── tasks.md         # Checklist detallado de tareas por capa
    ├── 002-post-detail-comments/
    │   ├── spec.md          # Detalle del post, reactividad del "Like" y comentarios nativos[cite: 2]
    │   ├── plan.md          # Estados compartidos/sincronizados + arquitectura del Method Channel (Dart/Kotlin/Swift)[cite: 2]
    │   └── tasks.md         # Checklist de vistas, puente nativo y tests[cite: 1, 2]
    └── 003-ui-polish-animations/
        ├── spec.md          # Transiciones y animaciones Hero entre lista y detalle
        ├── plan.md          # Enfoque de animación
        └── tasks.md         # Checklist de pulido de UX