; ============================================================================
; SensiLaunch - one-button app launcher
;
; Reads the apps pinned to the Windows taskbar and shows them in a small
; pop-up grid near the system tray. Click the tray icon (or press Win+`)
; to open the grid, click an app to launch it. Esc or clicking anywhere
; else closes the grid. The taskbar itself is left alone - it only needs
; to show apps that are actually running.
; ============================================================================

#Requires AutoHotkey v2.0
#SingleInstance Force

; ------------------------------------------------------------------ settings
COLUMNS   := 5     ; how many icons per row in the pop-up
CELL_W    := 92    ; width of one icon cell, in pixels
CELL_H    := 80    ; height of one icon cell, in pixels
PAD       := 10    ; space around the edge of the pop-up, in pixels
ICON_SIZE := 32    ; icon size, in pixels

; ------------------------------------------------------- find the pinned apps
; Windows stores one shortcut (.lnk) per pinned app in this folder.
pinDir := A_AppData "\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar"

apps := []         ; one entry per app: {Name, Link, Icon, IconNum}
seen := Map()      ; targets already added, so nothing shows up twice

if DirExist(pinDir) {
    Loop Files, pinDir "\*.lnk" {
        target := "", iconFile := "", iconNum := ""
        try FileGetShortcut(A_LoopFileFullPath, &target, , , , &iconFile, &iconNum)

        ; Skip shortcuts that do not point at a real program file
        ; (some Store app pins have no plain file target).
        if (target = "" || !FileExist(target) || seen.Has(target))
            continue
        seen[target] := true

        SplitPath(A_LoopFileFullPath, , , , &appName)
        if (iconFile = "")
            iconFile := target
        iconNum := (iconNum = "") ? 1 : Integer(iconNum)
        if (iconNum < 1)
            iconNum := 1

        apps.Push({ Name: appName, Link: A_LoopFileFullPath
                  , Icon: iconFile, IconNum: iconNum })
    }
}

; Sort the apps A-Z by name.
if (apps.Length > 1) {
    nameList := ""
    for app in apps
        nameList .= app.Name "`n"
    ordered := []
    used := Map()
    for name in StrSplit(Sort(Trim(nameList, "`n")), "`n") {
        for app in apps {
            if (app.Name = name && !used.Has(app.Link)) {
                used[app.Link] := true
                ordered.Push(app)
                break
            }
        }
    }
    apps := ordered
}

; ------------------------------------------------------------- icon helper
; Loads an app's icon. If that fails, falls back to a plain system icon
; so the cell is never broken.
GetIcon(path, num) {
    imgType := 0
    try return LoadPicture(path, "Icon" num " w" ICON_SIZE " h" ICON_SIZE, &imgType)
    try return LoadPicture(A_WinDir "\System32\shell32.dll"
                         , "Icon1 w" ICON_SIZE " h" ICON_SIZE, &imgType)
    return 0
}

; ------------------------------------------------------------- build the grid
popup := Gui("+AlwaysOnTop -Caption +ToolWindow +Border", "SensiLaunch")
popup.BackColor := "232328"
popup.MarginX := 0
popup.MarginY := 0
popup.SetFont("s9 cFFFFFF", "Segoe UI")
popup.OnEvent("Escape", (*) => HidePopup())

rows := Max(1, Ceil(apps.Length / COLUMNS))
popW := PAD * 2 + COLUMNS * CELL_W
popH := PAD * 2 + rows * CELL_H

if (apps.Length = 0) {
    popup.AddText("x" PAD " y" PAD " w" (COLUMNS * CELL_W) " Center"
                , "No pinned apps found.")
} else {
    for i, app in apps {
        col := Mod(i - 1, COLUMNS)
        row := (i - 1) // COLUMNS
        x := PAD + col * CELL_W
        y := PAD + row * CELL_H

        pic := popup.AddPicture("x" (x + (CELL_W - ICON_SIZE) // 2)
                              . " y" (y + 4)
                              . " w" ICON_SIZE " h" ICON_SIZE, "")
        hIcon := GetIcon(app.Icon, app.IconNum)
        if (hIcon)
            try pic.Value := "HICON:" hIcon
        pic.OnEvent("Click", Launch.Bind(app.Link))

        lbl := popup.AddText("x" x " y" (y + ICON_SIZE + 8)
                           . " w" CELL_W " h30 Center", app.Name)
        lbl.OnEvent("Click", Launch.Bind(app.Link))
    }
}

; ------------------------------------------------------------- show and hide
popupVisible := false

TogglePopup() {
    global popupVisible
    if (popupVisible)
        HidePopup()
    else
        ShowPopup()
}

ShowPopup() {
    global popup, popupVisible, popW, popH, inactiveChecks
    ; Park the grid in the bottom-right corner, just above the taskbar.
    MonitorGetWorkArea(MonitorGetPrimary(), , , &right, &bottom)
    popup.Show("x" (right - popW - 10) " y" (bottom - popH - 10)
             . " w" popW " h" popH)
    popupVisible := true
    SetTimer(WatchFocus, 150)
}

HidePopup() {
    global popup, popupVisible
    if (!popupVisible)
        return
    popup.Hide()
    popupVisible := false
    SetTimer(WatchFocus, 0)
}

; Clicking anywhere else on the screen closes the grid. The grid has to
; look inactive twice in a row (about 300 ms) before it closes, so a
; click on the tray icon itself is never mistaken for a click away.
inactiveChecks := 0
WatchFocus() {
    global popup, inactiveChecks
    if (WinActive("ahk_id " popup.Hwnd)) {
        inactiveChecks := 0
        return
    }
    inactiveChecks += 1
    if (inactiveChecks >= 2) {
        inactiveChecks := 0
        HidePopup()
    }
}

; Launching runs the pinned shortcut itself, so the app starts exactly
; the way it would from the taskbar (same arguments, same folder).
Launch(link, *) {
    HidePopup()
    try Run(link)
}

; ------------------------------------------------------------- tray and keys
TraySetIcon(A_WinDir "\System32\shell32.dll", 14)
A_IconTip := "SensiLaunch - click to open your apps"
A_TrayMenu.Add("Reload app list", (*) => Reload())
A_TrayMenu.Add()

; A single left-click on the tray icon opens/closes the grid.
; (0x404 is the tray icon message, 0x202 is "left button released".)
OnMessage(0x404, TrayNotify)
TrayNotify(wParam, lParam, msg, hwnd) {
    if (lParam = 0x202)
        TogglePopup()
}

; Win+` (the key above Tab) also opens/closes the grid.
#vkC0::TogglePopup()
