# Truco: Sombras del Destino — prototipo 0.1

Proyecto Godot 4 para probar una aventura narrativa de truco argentino en Android.

## Estructura
Los archivos del proyecto están directamente en la raíz del ZIP:
- `project.godot`
- `main.tscn`
- `scripts/`
- `assets/`
- `.github/workflows/android.yml`

## Instalación usando solamente GitHub desde el celular

1. Creá un repositorio vacío en GitHub.
2. En **Settings → Secrets and variables → Actions → New repository secret**, creá `PAT_TOKEN`.
3. Usá un Personal Access Token (classic) con permisos `repo` y `workflow` para ese repositorio.
4. Subí este ZIP sin descomprimir a la raíz del repositorio. Conservá exactamente el nombre `Sombras_del_Destino_Prototype_0.1.zip`.
5. Desde GitHub móvil/web, creá manualmente el archivo `.github/workflows/instalar-proyecto.yml` y pegá el contenido del archivo `instalar-proyecto.yml` entregado por separado.
6. En **Actions**, ejecutá `Instalar proyecto desde ZIP`.
7. El workflow extraerá el ZIP en la raíz y hará un commit usando `PAT_TOKEN`. Esto permite incorporar los archivos de `.github/workflows/` del ZIP.
8. Después de la instalación, ejecutá `Build Android APK` desde Actions. El APK aparecerá como Artifact si la exportación termina correctamente.

## Importante sobre PAT_TOKEN
GitHub no permite que el `GITHUB_TOKEN` normal cree o actualice archivos de workflows en todos los flujos de automatización. Por eso el bootstrap usa un PAT classic con los scopes `repo` y `workflow`. No compartas el token ni lo escribas en archivos del repositorio.

## Abrir / probar
El objetivo de este paquete es compilar el proyecto desde GitHub Actions, sin instalar Godot en una PC. La compilación Android depende de que la imagen del runner tenga Godot, export templates y Android SDK configurados correctamente.

## Contenido del prototipo
- Menú e introducción narrativa.
- Tres rivales de historia.
- Baraja española de 40 cartas.
- Jerarquía de cartas.
- Envido básico.
- Truco/retruco/vale cuatro simplificados.
- IA local heurística.
- Música ambiental sintética original.
- Ilustraciones vectoriales SVG originales.

## Limitaciones conocidas
Es una demo temprana, no un juego comercial terminado:
- La IA es heurística y todavía no juega como un experto.
- El envido y los cantos están simplificados; no incluye flor ni todas las secuencias reglamentarias.
- La resolución de empates de bazas es inicial y requiere validación contra reglas completas del truco argentino.
- No incluye guardado persistente de campaña, voces, cinemáticas ni multijugador.
- La exportación APK todavía debe verificarse en GitHub Actions.

Código de prototipo: MIT. Revisar licencia y créditos antes de distribuir.


## Correcciones de compilación (0.1.1)
- Corregido el valor de `TextureRect.stretch_mode` para Godot 4.3.
- El workflow instala Godot 4.3, las export templates oficiales, Java 17 y Android SDK.
- Configura el SDK/Java y un keystore temporal de depuración en el runner.
- Genera el APK como Artifact de GitHub Actions.
