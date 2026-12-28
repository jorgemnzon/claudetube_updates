# Claudetube

Compilaciones de uso personal basadas en [NewPipe](https://github.com/TeamNewPipe/NewPipe).
No es un proyecto oficial de NewPipe ni tiene relación con su equipo: no les envíes a ellos los
errores de esta aplicación.

- `claudetube.patch`: los cambios de Claudetube sobre la versión de NewPipe indicada en `base.txt`.
- `build.sh`: descarga NewPipe, aplica los cambios, usa el NewPipeExtractor más reciente, pasa las
  pruebas y compila.
- `export.sh`: vuelve a generar `claudetube.patch` desde la copia de trabajo.
- `.github/workflows/build.yml`: cada día comprueba si hay versiones nuevas y, si las hay, publica
  una actualización firmada. Si algo falla no se publica nada.

La firma necesita dos secretos del repositorio: `KEYSTORE_BASE64` y `KEYSTORE_PASSWORD`.

Licencia: GPL-3.0-or-later, igual que NewPipe.
