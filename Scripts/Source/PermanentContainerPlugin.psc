Scriptname PermanentContainerPlugin Hidden
{PermanentContainer.dll, which keeps the list of permanent containers in the save and stops the game from resetting them.}

; False if the DLL is missing or didn't load
bool Function IsLoaded() global native

int Function GetCount() global native
string Function GetContainerName(int index) global native
string Function GetPlace(int index) global native

; -1 if it isn't permanent
int Function IndexOf(ObjectReference box) global native

; False if it isn't a container
bool Function Add(ObjectReference box) global native
Function RemoveAt(int index) global native

; Whether a merchant sells from it
bool Function IsMerchantChest(ObjectReference box) global native
