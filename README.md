# Ecosistema Exponencial de Teoría Musical y Armonía Moderna

Aplicación multiplataforma (**Android Tablet**, **Windows** y **Web**) de Teoría Musical, Armonía Moderna y Entrenamiento Instrumental basada en **Sound before Sight (MLT)**, Grafo de Conocimiento **T0–T7**, Motor Bayesiano (**75%–80%**) con **Storage-Scaled Decay** y visualizadores sincronizados a 60 fps.

## Descarga Directa del APK (Android Tablet)

- **Recomendado (Tablets Android modernas — ARM64, 18.8 MB):**
  [Descargar ecosistema-musical-v1.0.0-arm64.apk](https://github.com/nicolasacevedozarq-rgb/ecosistema-musical/raw/release/v1.0.0/releases/ecosistema-musical-v1.0.0-arm64.apk)
- **Universal (Todas las arquitecturas — arm64-v8a / armeabi-v7a / x86_64, 51 MB):**
  [Descargar ecosistema-musical-v1.0.0-universal.apk](https://github.com/nicolasacevedozarq-rgb/ecosistema-musical/raw/release/v1.0.0/releases/ecosistema-musical-v1.0.0-universal.apk)

### Instalación en Tablet Android
1. Descarga el archivo `.apk` desde tu tablet.
2. Ábrelo desde **Archivos / Descargas**.
3. Si Android lo solicita, habilita **"Instalar apps desconocidas"** para tu navegador o gestor de archivos.
4. Instala y abre **Ecosistema Musical**. Funciona **100% offline-first** con motor de audio nativo Kotlin integrado.

## Arquitectura del Repositorio
- `sql/001_schema.sql` y `sql/002_seed.sql`: Esquema PostgreSQL (13 tablas relacionales + `concept_edges` tipificadas) y currículo T0–T7.
- `backend/`: API REST en Node.js (TypeScript) + PostgreSQL, motor bayesiano 75%–80%, sincronización offline-first y exportación MIDI/MusicXML.
- `flutter_app/`: App Flutter multiplataforma (Android Tablet / Windows / Web) + módulos nativos Kotlin (`AudioTrack`, `AudioRecord` YIN 7 pasos, `MidiManager`) y C++ DSP (`12-TET`, `5-Limit JI`, `7-Limit JI`).
