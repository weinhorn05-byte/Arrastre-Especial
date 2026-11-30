SetWorkingDir %A_ScriptDir%
SetBatchLines, -1
Thread, NoTimers, True

SendMode Input
SetTitleMatchMode, 2

IniRead, PosFija, Config.ini, Setting_Pos, PosFija
IniRead, ModoOrdenHUD, Config.ini, HUD, ModoOrdenHUD

If (PosFija == 1){
 TextPos:= "Conmutar lista junto al ratón"
 IcoPos:= "menu.ico"
 }Else{
  TextPos:= "Conmutar lista en posición fija"
  IcoPos:= "2220.ico"
 }

If (ModoOrdenHUD = alfabetico){
 TextOrden:= "Conmutar Orden según Archivo"
 IcoOrden:= "OrderList.png"
 }Else{
  TextOrden:= "Conmutar Orden Alfabético"
  IcoOrden:= "AlphabeticalSort.png"
 }

Menu, tray, Add
Menu, tray, Add, %TextPos%, CunmutaPos
Menu, tray, Icon, %TextPos%, Resources\%IcoPos%
Menu, tray, Add, %TextOrden%, ConmutaOrden
Menu, tray, Icon, %TextOrden%, Resources\%IcoOrden%
Menu, Tray, Icon, Resources\Lupa.ico
Menu, Tray, Tip, Arrastre Especial → Clic Izq+Ctrl Dcho

global NombresHUD := {}
Global OrdenNombresHUD := {}
ordenIdx := 0
;NombresHUD := Object()

Global texto, mostrado, PosFija, ModoOrden

;Cambiar nombre de los .exe, por nombres más identificables
Loop, Read, %A_ScriptDir%\Nombres_Reales.txt
    {
        linea := A_LoopReadLine

        ; Separar por TAB
        partes := StrSplit(linea, A_Tab)

        If (partes.Length() >= 2) {
            exe := Trim(partes[1])
            nombre := Trim(partes[2])

            NombresHUD[exe] := nombre
        }
    }
    
;Mantener Orden de Nombres de Archivo
If (FileExist(A_ScriptDir . "\Nombres_Reales.txt")) {
    Loop, Read, %A_ScriptDir%\Nombres_Reales.txt
    {
        linea := A_LoopReadLine
        partes := StrSplit(linea, A_Tab)

        If (partes.Length() >= 2) {
            exe := Trim(partes[1])
            nombre := Trim(partes[2])

            If (exe != "") {
                NombresHUD[exe] := nombre
                StringLower, exeLower, exe
                If (!OrdenNombresHUD.HasKey(exeLower)) {
                    ordenIdx++
                    OrdenNombresHUD[exeLower] := ordenIdx
                }
            }
        }
    }
}

; Lista de ejecutables a excluir, cargada una sola vez si existe el archivo
ExcluirExes := ""
archivoExcluir := "Excluir_Programas.txt"

If (FileExist(archivoExcluir)) {
    ExcluirExes := {}
    Loop, Read, %archivoExcluir%
    {
        linea := Trim(A_LoopReadLine, " `t`r`n")
        If (linea = "" || SubStr(linea, 1, 1) = ";") ; Ignora vacías o comentarios con ;
            Continue
        StringLower, lineaLower, linea
        ExcluirExes[lineaLower] := true
    }
}

; ============================================================
; CONFIGURACIÓN PARA ARRASTRE
; ============================================================
UmbralArrastre   := 8      ; píxeles para considerar arrastre
HUDAncho         := 240
HUDFuenteTam     := 11
HUDPadding       := 6
HUDSeparacion    := 4
PosHUDX          := A_ScreenWidth - HUDAncho - 120
PosHUDY          := 120

; ============================================================
; ESTADO INICIAL DE ARRASTRE
; ============================================================
Mostrando := false
ArrastrandoDetectado := false
BotonPulsado := false
OrigenX := 0, OrigenY := 0
ExeMap := {}     ; Id -> { exe, hwnd, titulo }

; ============================================================
; DETECTAR ARRASTRE - Al Pulsar un Número Ventana se Pone Bajo el Ratón
; ============================================================
~>^LButton:: ;Tecla Izquierda Ctrl + Mantener Pulsado Botón Izquierdo
    BotonPulsado := true
    ArrastrandoDetectado := false
    MouseGetPos, OrigenX, OrigenY
    SetTimer, ChequearArrastre, 30
Return

~LButton Up:: ; Soltar Botón Izquierdo Libera Proceso
    BotonPulsado := false
    SetTimer, ChequearArrastre, Off
    If (Mostrando) {
        OcultarHUD()
        Mostrando := false
        ArrastrandoDetectado := false
    }
Return

ChequearArrastre:
    If (!BotonPulsado) {
        SetTimer, ChequearArrastre, Off
        Return
    }
    If (ArrastrandoDetectado || Mostrando)
        Return
    MouseGetPos, x, y
    If (Abs(x - OrigenX) > UmbralArrastre || Abs(y - OrigenY) > UmbralArrastre) {
        ArrastrandoDetectado := true
        MostrarHUD()
    }
Return

; ============================================================
; TECLAS Para Llamar a las Aplicaciones en el ARRASTRE
; ============================================================
Hotkey, 1, TeclaNum, Off
Hotkey, 2, TeclaNum, Off
Hotkey, 3, TeclaNum, Off
Hotkey, 4, TeclaNum, Off
Hotkey, 5, TeclaNum, Off
Hotkey, 6, TeclaNum, Off
Hotkey, 7, TeclaNum, Off
Hotkey, 8, TeclaNum, Off
Hotkey, 9, TeclaNum, Off
Hotkey, 0, TeclaNum, Off

~Esc::
    BotonPulsado := false
    ArrastrandoDetectado := false
    SetTimer, ChequearArrastre, Off

    If (Mostrando) {
        OcultarHUD()
        Mostrando := false
    } Else {
        SendInput {Blind}{Esc}
    }
Return

TeclaNum:
  numero := (A_ThisHotkey = "0") ? 10 : A_ThisHotkey
  MoverExeBajoRaton(A_ThisHotkey)
Return

; ============================================================
;           FUNCIONES PARA EL GUION DE ARRASTRE
; ============================================================
; Recolectar .Exe con al Menos una Ventana Visible (ordenados alfabéticamente)
RecolectarExes() {
    global ExeMap, NombresHUD, OrdenNombresHUD, ExcluirExes, ModoOrdenHUD

    ExeMap := {}
    vistos := {}
    listaOrden := ""

    WinGet, lista, List,,, Program Manager
    Id := 0
    Loop, %lista% {
        hwnd := lista%A_Index%

        WinGetTitle, titulo, ahk_id %hwnd%
        If (titulo = "")
            Continue

        WinGet, exStyle, ExStyle, ahk_id %hwnd%
        If (exStyle & 0x80)
            Continue

        WinGet, estilo, Style, ahk_id %hwnd%
        If !(estilo & 0x10000000)
            Continue

        WinGet, pname, ProcessName, ahk_id %hwnd%
        If (pname = "")
            Continue

        If (pname = "explorer.exe" && titulo = "Program Manager")
            Continue

        StringLower, pnameLower, pname

        If (IsObject(ExcluirExes) && ExcluirExes.HasKey(pnameLower))
            Continue

        If (vistos.HasKey(pnameLower))
            Continue
        vistos[pnameLower] := true

        Id++
        ExeMap[Id] := { exe: pname, hwnd: hwnd, titulo: titulo }

        nombreVisible := NombresHUD.HasKey(pname) ? NombresHUD[pname] : pname
        StringLower, nombreLower, nombreVisible

        If (ModoOrdenHUD = "alfabetico") {
            claveOrden := nombreLower
        } Else {
            If (IsObject(OrdenNombresHUD) && OrdenNombresHUD.HasKey(pnameLower)) {
                posPad := SubStr("000000" . OrdenNombresHUD[pnameLower], -5)
                claveOrden := "0_" . posPad . "_" . nombreLower
            } Else {
                claveOrden := "1_999999_" . nombreLower
            }
        }

        listaOrden .= claveOrden . "|" . Id . "`n"
    }

    If (Id = 0)
        Return 0

    StringTrimRight, listaOrden, listaOrden, 1
    Sort, listaOrden, D`n

    nuevoExeMap := {}
    nuevoId := 0
    Loop, Parse, listaOrden, `n
    {
        If (A_LoopField = "")
            Continue

        posPipe := InStr(A_LoopField, "|", false, 0)
        If (!posPipe)
            Continue

        idTemp := SubStr(A_LoopField, posPipe + 1) + 0
        If (ExeMap.HasKey(idTemp)) {
            nuevoId++
            nuevoExeMap[nuevoId] := ExeMap[idTemp]
        }
    }

    ExeMap := nuevoExeMap
    Return nuevoId
}

; ============================================================
; HUD
; ============================================================
MostrarHUD() {
    global ExeMap, NombresHUD, HUDAncho, HUDFuenteTam, HUDPadding, HUDSeparacion
    global PosHUDX, PosHUDY, Mostrando, PosFija

    IniRead, PosFija, Config.ini, Setting_Pos, PosFija
    CoordMode, Mouse, Screen
    MouseGetPos, mx, my

    n := RecolectarExes()
    If (n = 0)
        Return

    ; Calcular alto total
    altoFila := HUDFuenteTam * 2 + HUDPadding * 2
    altoTotal := n * (altoFila + HUDSeparacion) + HUDPadding * 2

    Gui, HUD: New, +AlwaysOnTop -Caption +ToolWindow +E0x20 +HwndHudHwnd, HUD
    Gui, HUD: Color, cdcdcd
    Gui, HUD: Margin, %HUDPadding%, %HUDPadding%
    Gui, HUD: Font, s%HUDFuenteTam% bold cBlack, Segoe UI

y := HUDPadding
    Loop, %n% {
        info := ExeMap[A_Index]
        
        exeOriginal := info.exe    ; Ej: "Totalcmd64.exe"
        nombreBase := exeOriginal ; Por defecto usamos este si no hay traducción

        ; 1. Comprobamos si existe un nombre personalizado en el array NombresHUD
        If (NombresHUD.HasKey(exeOriginal)) {
            nombreBase := NombresHUD[exeOriginal] ; Aquí se queda como "Total Commander"
        }

        ; 2. El nombre que se mostrará visualmente en el texto del HUD
        nombreTexto := nombreBase
        If (!NombresHUD.HasKey(exeOriginal)) {
            ; Si no estaba en el array, le quitamos el .exe y ponemos la primera en mayúscula
            StringReplace, nombreTexto, nombreTexto, .exe,, All
            StringUpper, nombreTexto, nombreTexto, T
        }

        ; Recortar texto si es muy largo
        If (StrLen(nombreTexto) > 22)
            nombreTexto := SubStr(nombreTexto, 1, 20) . "…"

        texto := A_Index . "  →  " . nombreTexto

        ; --- 3. BÚSQUEDA DEL ICONO USANDO EL NOMBRE "BONITO" ---
        rutaCarpetaIconos := A_ScriptDir . "\iconos\" 
        
        ; Buscará una imagen llamada exactamente igual que el nombre bonito (ej: "Total Commander.png")
        rutaIcono := rutaCarpetaIconos . nombreBase . ".png"

        ; --- TAMAÑO FIJO DEL ICONO (Cuadrado perfecto) ---
        tamIcono := 22        ; Ancho y alto fijos en píxeles
        espacioIcono := 12     ; Separación entre el icono y el texto

        rutaCarpetaIconos := A_ScriptDir . "\iconos\" 
        rutaIcono := rutaCarpetaIconos . nombreBase . ".png"

        IfExist, %rutaIcono%
        {
            ; Calculamos un pequeño margen vertical para centrar el icono 
            ; exactamente en medio de la altura de la fila (altoFila)
            yIcono := y + ((altoFila - tamIcono) // 2)

            ; Pintamos la imagen cuadrada y forzada a tamIcono x tamIcono
            Gui, HUD: Add, Picture, x%HUDPadding% y%yIcono% w%tamIcono% h%tamIcono% +E0x20, %rutaIcono%
            
            ; Desplazamos el texto a la derecha dejando hueco para el icono fijo
            posXTexto := HUDPadding + tamIcono + espacioIcono
            anchoTextoReducido := HUDAncho - (tamIcono + espacioIcono)
        }
        Else
        {
            ; Si no hay icono, el texto ocupa todo el ancho normal
            posXTexto := HUDPadding
            anchoTextoReducido := HUDAncho
        }
        ; -------------------------------------------------------

        Gui, HUD: Add, Text, x%posXTexto% y%y% w%anchoTextoReducido% h%altoFila% +0x200 Backgroundbcdcdcd, %texto%
        
        y += altoFila + HUDSeparacion
    }

 ; --- Antes de mostrar la ventana fijar según variable ---
   If (PosFija = 0) { ; 0 = Junto al ratón
    CoordMode, Mouse, Screen ; Asegura que mx y my usen coordenadas de pantalla y no de ventana activa
    MouseGetPos, mx, my
    PosHUDX := mx + 20
    PosHUDY := my - 260
 } else { ; 1 = Posición fija
    PosHUDX := A_ScreenWidth - HUDAncho - 120
    PosHUDY := 120
}
    
    Gui, HUD: Show, x%PosHUDX% y%PosHUDY% w%HUDAncho% h%altoTotal% NoActivate
    WinSet, Transparent, 230, ahk_id %HudHwnd%
    WinSet, ExStyle, +0x80020, ahk_id %HudHwnd%

    Loop, 9
        Hotkey, %A_Index%, TeclaNum, On

    Mostrando := true
}
; ============================================================
; Auto-ocultar HUD
; ============================================================
OcultarHUD() {
    Loop, 9
        Hotkey, %A_Index%, TeclaNum, Off
    Gui, HUD: Destroy
}

; ============================================================
; ACCIÓN al Arrastrar
; ============================================================
MoverExeBajoRaton(Tecla) {
    global ExeMap

    ; Lista de ejecutables a los que NO queremos cambiar el tamaño
    ; Si se quiere añadir más, mantener el patrón -> , "PotPlayerMini64.exe": true. (coma, espacio, nombre real de la aplicación entre comillas, : true), en lineas separadas
    static SinRedimensionar := { "AIMP.exe": true, "PotPlayerMini64.exe": true }

    If (!ExeMap.HasKey(Tecla))
        Return

    info := ExeMap[Tecla]
    hwnd := info.hwnd

    If (!WinExist("ahk_id " . hwnd)) {
        Program := info.exe
        WinGet, hwnds, List, ahk_exe %Program%
        If (hwnds = 0)
            Return
        hwnd := hwnds1
    }

    ; Obtener nombre real del proceso por si se re-localizó
    WinGet, procActual, ProcessName, ahk_id %hwnd%
    bloquearTam := SinRedimensionar.HasKey(procActual)

    CoordMode, Mouse, Screen
    MouseGetPos, mx, my

    SysGet, MonitorCount, MonitorCount
    SysGet, Mon, MonitorWorkArea, 1

    Loop, %MonitorCount%
    {
        SysGet, TempMon, MonitorWorkArea, %A_Index%
        if (mx >= TempMonLeft && mx <= TempMonRight && my >= TempMonTop && my <= TempMonBottom)
        {
            MonLeft := TempMonLeft
            MonRight := TempMonRight
            MonTop := TempMonTop
            MonBottom := TempMonBottom
            break
        }
    }

    WinGet, minmax, MinMax, ahk_id %hwnd%
    if (minmax = 1) {
        WinRestore, ahk_id %hwnd%
        Sleep, 50
    }

    if (bloquearTam) {
        ; Leer tamaño actual y NO modificarlo
        WinGetPos,,, useW, useH, ahk_id %hwnd%
    } else {
        monW := MonRight - MonLeft
        monH := MonBottom - MonTop
        useW := (1920 > monW) ? monW : 1920
        useH := (1080 > monH) ? monH : 1080
    }

    newX := mx - (useW / 2)
    newY := my - (useH / 2)

    if (newX < MonLeft)
        newX := MonLeft
    if (newY < MonTop)
        newY := MonTop
    if (newX + useW > MonRight)
        newX := MonRight - useW
    if (newY + useH > MonBottom)
        newY := MonBottom - useH

    if (bloquearTam) {
        ; Solo mover X e Y
        WinMove, ahk_id %hwnd%,, %newX%, %newY%
    } else {
        ; Mover y aplicar ancho/alto
        WinMove, ahk_id %hwnd%,, %newX%, %newY%, %useW%, %useH%
    }

    WinActivate, ahk_id %hwnd%
}

;Rutina de Conmutadores del Menú
CunmutaPos:
    PrevTextPos := TextPos
    PosFija := (PosFija = 0) ? 1 : 0

    If (PosFija = 1) {
        SoundPlay, Resources\ToggleOff.mp3
        TextPos := "Conmutar lista junto al ratón"
        IcoPos := "menu.ico"
    } Else {
        SoundPlay, Resources\ToggleOn.mp3
        TextPos := "Conmutar lista en posición fija"
        IcoPos := "2220.ico"
    }

    IniWrite, %PosFija%, Config.ini, Setting_Pos, PosFija

    If (PrevTextPos != "" && PrevTextPos != TextPos) {
        Try Menu, Tray, Delete, %PrevTextPos%
    }

    Try Menu, Tray, Add, %TextPos%, CunmutaPos
    Try Menu, Tray, Icon, %TextPos%, Resources\%IcoPos%
Return

ConmutaOrden:
    PrevTextOrden := TextOrden
    ModoOrdenHUD := (ModoOrdenHUD = "alfabetico") ? "archivo" : "alfabetico"

    If (ModoOrdenHUD = "alfabetico") {
        SoundPlay, Resources\ToggleOff.mp3
        TextOrden := "Conmutar Orden según Archivo"
        IcoOrden  := "OrderList.png"
    } Else {
        SoundPlay, Resources\ToggleOn.mp3
        TextOrden := "Conmutar Orden Alfabético"
        IcoOrden  := "AlphabeticalSort.png"
    }

    IniWrite, %ModoOrdenHUD%, Config.ini, HUD, ModoOrdenHUD

    If (PrevTextOrden != "" && PrevTextOrden != TextOrden) {
        Try Menu, Tray, Rename, %PrevTextOrden%, %TextOrden%
    } Else {
        Try Menu, Tray, Add, %TextOrden%, ConmutaOrden
    }

    Try Menu, Tray, Icon, %TextOrden%, Resources\%IcoOrden%
Return