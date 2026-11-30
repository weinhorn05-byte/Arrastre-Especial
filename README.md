# Selector Rápido de Ventanas al Arrastrar Archivos (AutoHotkey 1.1)

Utilidad desarrollada en **AutoHotkey [v1]** que agiliza el envío de archivos entre ventanas mediante *drag & drop* asistido por teclado.

[![Ver demostración en YouTube](https://img.youtube.com/vi/xtNAfrWa3QI/maxresdefault.jpg)](https://www.youtube.com/watch?v=xtNAfrWa3QI)

## Funcionamiento técnico

1. **Detección de arrastre + modificador:** Al arrastrar un archivo con el ratón mientras se mantiene pulsada la tecla **Ctrl derecho (`RCtrl`)**, el script intercepta el estado y despliega una interfaz gráfica (**GUI semitransparente**).
2. **Enumeración dinámica de ventanas:** La GUI lista las aplicaciones y ventanas abiertas activas en el sistema, asignando un índice numérico correlativo a cada una.
3. **Selección y reposicionamiento:** Al mantener `RCtrl` (o al soltarlo según el modo configurado) y pulsar el número asignado, el script activa la ventana seleccionada y la **reposiciona automáticamente bajo las coordenadas actuales del cursor**, permitiendo soltar el archivo directamente sobre ella sin desplazamientos largos de ratón.

## Requisitos

* **Sistema operativo:** Windows 10 / Windows 11.
* **Intérprete:** [AutoHotkey v1.1](https://www.autohotkey.com/)

## Instalación y uso

1. Descarga el paquete completo desde la sección **[Releases](../../releases)** (o descarga el repositorio en ZIP).
2. Descomprime todos los archivos en una misma carpeta respetando su estructura interna:
   ├── Arrastre Special.ahk
   ├── Config.ini
   ├── Nombres_Reales.txt
   ├── Excluir_Programas.txt
   ├── Resources/       # Iconos y recursos necesarios (no mover de ruta) 
   └── Iconos/          # Iconos de los progamas
