Scriptname PermanentContainerMCM extends SKI_ConfigBase
{The mod's pages in SkyUI's Mod Configuration Menu. The hotkey is kept in PermanentContainerList, on the same quest, and the containers in the DLL, see PermanentContainerPlugin.}

PermanentContainerList Property HotkeyScript Hidden
    PermanentContainerList Function Get()
        return (self as Quest) as PermanentContainerList
    EndFunction
EndProperty

; The options on screen. -1 when they're not on the open page
int _hotkeyOption
int _clearHotkeyOption
int _moreOption
int[] _removeOptions ; One per row

int _firstRow = 0 ; The container in the first row

int Function ROWS() global
    return 50 ; Each takes two of the 128 places on an MCM page
EndFunction

int Function GetVersion()
    return 1
EndFunction

Event OnConfigInit()
    ModName = "Permanent Container"
    Pages = new string[2]
    Pages[0] = "Containers"
    Pages[1] = "Settings"
EndEvent

Event OnGameReload()
    parent.OnGameReload() ; SkyUI's own part
    HotkeyScript.CheckPlugin()
EndEvent

Event OnConfigOpen()
    _firstRow = 0
EndEvent

Event OnPageReset(string page)
    ; SkyUI uses the same numbers for another page's options
    _hotkeyOption = -1
    _clearHotkeyOption = -1
    _moreOption = -1
    _removeOptions = Utility.CreateIntArray(1, -1) ; Never without entries: SKSE would make it None, which can't be searched

    SetCursorFillMode(LEFT_TO_RIGHT)
    if page == "Settings"
        ShowSettings()
    else
        ShowContainers()
    endIf
EndEvent

Function ShowContainers()
    int count = PermanentContainerPlugin.GetCount()
    if _firstRow >= count
        _firstRow = 0
    endIf
    int shown = count - _firstRow
    if shown > ROWS()
        shown = ROWS()
    endIf

    AddHeaderOption("Permanent containers: " + count)
    AddHeaderOption("")
    if count == 0
        if HotkeyScript.GetHotkey() > 0
            AddTextOption("Look at a container and press the hotkey", "", OPTION_FLAG_DISABLED)
        else
            AddTextOption("Set a hotkey on the Settings page first", "", OPTION_FLAG_DISABLED)
        endIf
        return
    endIf
    if count > ROWS()
        _moreOption = AddTextOption("Showing " + (_firstRow + 1) + " to " + (_firstRow + shown), "Next")
        AddEmptyOption()
    endIf

    _removeOptions = Utility.CreateIntArray(shown, -1)
    int i = 0
    while i < shown
        AddTextOption(PermanentContainerPlugin.GetContainerName(_firstRow + i), PermanentContainerPlugin.GetPlace(_firstRow + i))
        _removeOptions[i] = AddTextOption("", "Remove")
        i += 1
    endWhile
EndFunction

Function ShowSettings()
    int hotkey = HotkeyScript.GetHotkey()
    int clearFlags = OPTION_FLAG_NONE
    if hotkey <= 0
        clearFlags = OPTION_FLAG_DISABLED
    endIf
    _hotkeyOption = AddKeyMapOption("Hotkey", hotkey, OPTION_FLAG_WITH_UNMAP)
    _clearHotkeyOption = AddTextOption("Clear hotkey", "Clear", clearFlags)
EndFunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;           Options           ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

Event OnOptionSelect(int option)
    if option == _clearHotkeyOption
        ChangeHotkey(-1)
        return
    elseIf option == _moreOption
        _firstRow += ROWS() ; ShowContainers goes back to the start after the last ones
        ForcePageReset()
        return
    endIf
    int row = _removeOptions.Find(option)
    if row >= 0
        int index = _firstRow + row
        string text = PermanentContainerPlugin.GetContainerName(index) + " (" + PermanentContainerPlugin.GetPlace(index) + ") will no longer be permanent."
        if ShowMessage(text + " Anything you leave inside is lost when the area resets.", true, "Remove", "Cancel")
            PermanentContainerPlugin.RemoveAt(index)
            ForcePageReset()
        endIf
    endIf
EndEvent

; SkyUI's own reset-to-default button
Event OnOptionDefault(int option)
    if option == _hotkeyOption
        ChangeHotkey(-1)
    endIf
EndEvent

Event OnOptionKeyMapChange(int option, int keyCode, string conflictControl, string conflictName)
    if option != _hotkeyOption
        return
    endIf
    ; Clearing the key arrives as -1. It never conflicts, but another mod without a key can say it does
    if keyCode > 0 && conflictControl != "" && keyCode != HotkeyScript.GetHotkey()
        string text = "This key is already used for " + conflictControl
        if conflictName != ""
            text += " (" + conflictName + ")"
        endIf
        if !ShowMessage(text + ". Use it anyway?", true, "$Yes", "$No")
            return
        endIf
    endIf
    ChangeHotkey(keyCode)
EndEvent

Function ChangeHotkey(int keyCode)
    HotkeyScript.SetHotkey(keyCode)
    ForcePageReset() ; Shows the key, and turns Clear on or off
EndFunction

; Shown by other mods when the player picks the same key there
string Function GetCustomControl(int keyCode)
    if keyCode > 0 && keyCode == HotkeyScript.GetHotkey()
        return "Make container permanent"
    endIf
    return ""
EndFunction

Event OnOptionHighlight(int option)
    if option == _hotkeyOption
        SetInfoText("Look at a container and press it to make the container permanent. Press it again on the same container to undo that.")
    elseIf option == _clearHotkeyOption
        SetInfoText("Removes the key. Your permanent containers stay permanent.")
    elseIf option == _moreOption
        SetInfoText("Shows the next containers.")
    elseIf _removeOptions.Find(option) >= 0
        SetInfoText("Makes it a normal container again. Take your things out first: they're lost when the area resets.")
    endIf
EndEvent
