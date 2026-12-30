;###{
;###"Icon": "Icons/g1r", 
;###"Name": "G1R Save", 
;###"States": [
;###{
;###"TitleAlignment": "bottom", 
;###"FontSize": "9",
;###"TitleColor": "#FF8800"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "Create Quicksave in G1R", 
;###"UUID": "com.gothiciii.gothicr"
;###}
#NoTrayIcon
#include ..\lib\json.ahk
if A_Args.Length<4
	ExitApp
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_gothicr(context, event, *)
{
	If event="KeyDown"
	{
		try {
			WinActivate("ahk_exe G1R-Win64-Shipping.exe")
			Send "{F5}"
			sleep 2550
			DirCopy("C:\Users\Tom\AppData\Local\G1R\Saved","C:\Users\Tom\AppData\Local\G1R\Saved_" A_Now ,1)
			Soundplay("*64")
			CreateJSON_Answer(context, "Save ok!", "..\Icons\g1r.png",1)
			sleep 2000
			}
		catch 
		{
			CreateJSON_Answer(context, "Error saving!", "..\Icons\g1r.png",2)
			Soundplay("*16")
			sleep 2000
		}
	}
	CreateJSON_Answer(context, "G1R Save", "..\Icons\g1r.png")
}