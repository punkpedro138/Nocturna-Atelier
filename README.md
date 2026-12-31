# NOCTURNA Atelier — 2D

Aplicación Android en Godot 4 para diseño de vestuario histórico, gótico y cosplay.

## Estado de esta base
- Interfaz vertical de atelier con paneles oscuros y detalles dorados.
- Figurines vectoriales neutros, femeninos y masculinos.
- Vistas frontal, posterior y perfiles.
- Ajustes de proporciones generales, altura y cintura.
- Capas iniciales de vestuario con visibilidad independiente y paleta de color.
- Guardado local de configuración JSON.
- Workflow de GitHub Actions para exportar APK Android.

## Compilar
Abrir `project.godot` con Godot 4.3 y configurar el SDK Android para exportar localmente. En GitHub, el workflow `.github/workflows/android.yml` intenta generar `build/NOCTURNA_Atelier.apk` al hacer push a `main` o ejecutar manualmente la acción.

## Limitaciones conocidas
Esta iteración es una base visual y de interacción; no es todavía un editor de patrones profesional. Las prendas aún son formas vectoriales de demostración. Antes de publicar, validar el proyecto en Godot 4.3 y probar la APK en un dispositivo Android real.