; =========================================================================
; CONFIGURACIÓN DE LOS PROGRAMAS (Cámbialos si cambian de nombre)
; =========================================================================
VT_Exe := "ahk_exe VideoThumbnailsMaker.exe"
Conv_Exe := "ahk_exe VideoConverterFactoryPro.exe"  ;<-- Cambia esto por el tuyo


; =========================================================================
; MACRO 1: MAYÚS (SHIFT) -> ABRE EL CREADOR DE THUMBNAILS
; =========================================================================
~+LButton::
start_shift := A_TickCount

While GetKeyState("Shift", "P")
    Sleep, 50

If (A_TickCount - start_shift < 1200)
    Return

MouseGetPos, MouseX, MouseY
WinRestore, %VT_Exe%
Sleep, 50
WinGetPos,,, WinWidth, WinHeight, %VT_Exe%
NewX := MouseX - (WinWidth / 2)
NewY := MouseY - (WinHeight / 2)
WinMove, %VT_Exe%,, %NewX%, %NewY%
WinActivate, %VT_Exe%
Return


; =========================================================================
; MACRO 2: CONTROL (CTRL) -> ABRE EL CONVERTIDOR DE VÍDEO
; =========================================================================
~^LButton::  ; El símbolo "^" representa a la tecla Ctrl en AutoHotkey
start_ctrl := A_TickCount

; Bucle que vigila el estado FÍSICO de la tecla Control
While GetKeyState("Ctrl", "P")
    Sleep, 50

If (A_TickCount - start_ctrl < 1200)
    Return

MouseGetPos, MouseX, MouseY
WinRestore, %Conv_Exe%
Sleep, 50
WinGetPos,,, WinWidth, WinHeight, %Conv_Exe%
NewX := MouseX - (WinWidth / 2)
NewY := MouseY - (WinHeight / 2)
WinMove, %Conv_Exe%,, %NewX%, %NewY%
WinActivate, %Conv_Exe%
Return
