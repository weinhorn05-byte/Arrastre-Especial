#NoEnv
#Persistent
#SingleInstance, Force

; Establecemos un tiempo de espera para la detección de arrastre
SetTimer, CheckDragAndCtrl, 50
return

CheckDragAndCtrl:
    ; Comprobamos si el botón izquierdo del ratón está presionado
    ; y si la tecla Ctrl izquierda también está presionada
    if (GetKeyState("LButton", "P") && GetKeyState("LCtrl", "P"))
    {
        ; Si la ventana objetivo no está activa, la activamos
        if !WinActive("ahk_exe VideoThumnailsMaker.exe")
        {
            WinActivate, ahk_exe VideoThumnailsMaker.exe
            ; Pequeña pausa para asegurar que la ventana se activa
            Sleep, 50
        }
    }
return