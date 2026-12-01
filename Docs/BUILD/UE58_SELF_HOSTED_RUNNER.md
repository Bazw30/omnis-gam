# OMNIS — Runner de certificación Unreal Engine 5.8 (Windows)

## Objetivo

El workflow `.github/workflows/ue58-windows-build.yml` compila y prueba OMNIS en una máquina Windows que tenga Unreal Engine 5.8.x instalado. GitHub-hosted runners no incluyen Unreal Engine ni una licencia/instalación del motor.

## Requisitos de la máquina

- Windows 10/11 x64.
- Unreal Engine **5.8.x** instalado y ejecutable.
- Visual Studio 2022 con Desktop development with C++, MSVC v143 y Windows SDK compatibles.
- Git y Git LFS.
- PowerShell 7 recomendado.
- Espacio libre suficiente para compilar, cocinar y empaquetar cliente y servidor.
- Acceso de red a GitHub y a los recursos del motor.


## Preflight local antes de registrar el runner

Desde la raíz del repositorio, abre PowerShell 7 y ajusta la ruta a la instalación real:

    $env:UE_ENGINE_ROOT = "C:\Program Files\Epic Games\UE_5.8"
    git lfs install
    git lfs pull
    pwsh -NoProfile -File Tools/Build/preflight_omnis_windows.ps1

El preflight comprueba Unreal 5.8.x, UBT/UAT/Editor, Visual Studio 2022 con MSVC, los seis plugins propios, Git LFS y que los 63 OBJ ya no sean punteros LFS. Guarda un informe JSON en Saved/Logs/.

Si pasa, puedes comprobar localmente los tres targets antes de configurar GitHub Actions:

    pwsh -NoProfile -File Tools/Build/build_omnis_windows.ps1 -IncludeServer

Este comando compila Editor, Game y Dedicated Server. No cocina ni empaqueta el juego y no sustituye el workflow completo. Conserva los logs; no declares el build aprobado si UBT devuelve errores.

## Seguridad del runner

- Usa una cuenta Windows dedicada y permisos mínimos.
- Mantén la etiqueta omnis-ue58 solo en el equipo que tenga el motor/toolchain correcto.
- No pegues el token de registro del runner en chats, issues, scripts versionados ni logs.
- No habilites este runner para ejecutar código de forks o pull requests no confiables.
- El workflow crea artefactos de evidencia; no publica automáticamente a Steam, Xbox, PlayStation ni otra tienda.

## Registrar el runner

1. Abre el repositorio `jhonbaza403/omnis-game` en GitHub.
2. Ve a **Settings → Actions → Runners → New self-hosted runner → Windows → x64**.
3. Descarga el runner usando el enlace y los comandos que GitHub muestre en esa pantalla.
4. Ejecuta la configuración interactiva en una carpeta dedicada del equipo.
5. Añade la etiqueta personalizada exacta: `omnis-ue58`. Conserva las etiquetas predeterminadas `self-hosted`, `Windows` y `X64`.
6. Instala e inicia el servicio del runner siguiendo las instrucciones que GitHub muestre para esa instalación.
7. Comprueba que el runner aparece como **Idle/Online** en Settings → Actions → Runners.

**Seguridad:** el token de registro es temporal y privado. No lo pegues en chats, archivos del repositorio, variables públicas ni logs. El runner debe ejecutarse con una cuenta de Windows dedicada y permisos mínimos. No habilites ejecución de código de pull requests de colaboradores desconocidos en esta máquina.

## Variable de repositorio

En **Settings → Secrets and variables → Actions → Variables**, crea:

- Nombre: `UE_ENGINE_ROOT`
- Valor: ruta real de la instalación UE 5.8.x, es decir, la carpeta que contiene `Engine/Build/Build.version`.

No se necesita guardar una API key ni una contraseña para compilar el proyecto.

## Ejecutar y revisar

El workflow se activa al actualizar los archivos del proyecto en `audit/omnis-360-baseline`, o manualmente desde **Actions → OMNIS — Unreal Engine 5.8 Windows Release Gate → Run workflow**.

El gate exige, en este orden:

1. Git LFS hidratado (63 OBJ).
2. Unreal 5.8.x y toolchain detectados.
3. UBT para Editor, Game y Dedicated Server.
4. Mapa nativo World Partition y assets/materiales importados.
5. Ocho pruebas Unreal Automation requeridas.
6. Cook/package del cliente Win64.
7. Smoke test del cliente.
8. Cook/package del servidor dedicado Win64.
9. Smoke test del servidor y su NetDriver.
10. Manifiestos SHA-256 y promoción atómica del candidato con rollback.

Un estado **queued/pending** significa que GitHub todavía no ha asignado un runner compatible. Un resultado **success** del workflow estático no sustituye este gate nativo.
