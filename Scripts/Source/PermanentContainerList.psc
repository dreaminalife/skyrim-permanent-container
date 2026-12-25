Scriptname PermanentContainerList extends Quest
{The hotkey. The list of permanent containers is in the DLL, see PermanentContainerPlugin. The MCM is in PermanentContainerMCM, on the same quest.}

Message Property UndoMenu Auto ; Shown when the hotkey is pressed on a container that's permanent already

int _hotkey = -1 ; -1 is no key

int Function GetHotkey()
    return _hotkey
EndFunction

; -1 for no key. SKSE keeps it in the save, so it isn't registered again on load
Function SetHotkey(int keyCode)
    if _hotkey > 0
        UnregisterForKey(_hotkey)
    endIf
    if keyCode > 0
        _hotkey = keyCode
        RegisterForKey(_hotkey)
    else
        _hotkey = -1
    endIf
EndFunction

Function CheckPlugin()
    if !PermanentContainerPlugin.IsLoaded()
        Debug.MessageBox("Permanent Container: your containers aren't protected, because PermanentContainer.dll is missing or didn't load. Don't go on with this save until it's fixed.")
    endIf
EndFunction

Event OnKeyDown(int keyCode)
    if keyCode != _hotkey || Utility.IsInMenuMode() || UI.IsTextInputEnabled()
        return
    endIf
    ObjectReference target = Game.GetCurrentCrosshairRef()
    if !target
        Debug.Notification("Look at a container to make it permanent.")
    elseIf target as Actor
        Debug.Notification("Only containers can be made permanent, not people or bodies.")
    elseIf !(target.GetBaseObject() as Container)
        Debug.Notification("That isn't a container.")
    elseIf !PermanentContainerPlugin.IsLoaded()
        CheckPlugin()
    elseIf PermanentContainerPlugin.IndexOf(target) >= 0
        if UndoMenu.Show() == 0
            PermanentContainerPlugin.RemoveAt(PermanentContainerPlugin.IndexOf(target))
            Debug.Notification(target.GetDisplayName() + " is no longer permanent.")
        endIf
    elseIf PermanentContainerPlugin.IsMerchantChest(target)
        Debug.Notification("A merchant's stock can't be made permanent.")
    elseIf PermanentContainerPlugin.Add(target)
        Debug.Notification(target.GetDisplayName() + " is now permanent.")
    endIf
EndEvent
