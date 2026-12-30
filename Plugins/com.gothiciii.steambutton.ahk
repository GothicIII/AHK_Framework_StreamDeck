;###{
;###"Icon": "Icons/Steam", 
;###"Name": "Steambutton", 
;###"States": [
;###{
;###"Image": "Icons/Steam"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "Toggles Online/Icognito", 
;###"UUID": "com.gothiciii.steambutton"
;###}
#NoTrayIcon
#include ..\lib\json.ahk
if A_Args.Length<4
	ExitApp
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

; sometimes shows wrong status. Maybe coming from SystemDidWakeUp not triggering correctly
com_gothiciii_steambutton(context,event,state,*)
{
	png:="",status:=0
	;Msgbox(event "," state,,"T1")
	if event="SystemDidWakeUp"
		Return
	if state=0
	{
		if event="KeyDown" 
			run("steam://friends/status/invisible")
		png := "..\Icons\Steam_Icog.png"
	}
	if state=1
	{
		if event="KeyDown" 
			run("steam://friends/status/online")
		png := "..\Icons\Steam_Online.png"	
	}
	if !ProcessExist("steam.exe")
	{
		png := "..\Icons\Steam_NoRun.png"
		if event="KeyDown"
		{		
			run("steam://friends/status/invisible")
			png := "..\Icons\Steam_Icog.png", status:=1
		}
	}
	if state!=0 or png!=""
		CreateJSON_Answer(context,"",png,status)
	; fixes double inputs after longer sleep?
	sleep 1000
}