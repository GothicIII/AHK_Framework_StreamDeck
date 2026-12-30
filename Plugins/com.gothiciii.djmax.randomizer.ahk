;###{
;###"Name": "DJMaxRandomizer - 1/3", 
;###"States": [
;###{
;###"TitleAlignment": "middle", 
;###"FontSize": "8",
;###"Title":"1/3 init"
;###},
;###{
;###"TitleAlignment": "middle", 
;###"FontSize": "12",
;###"Title":"1/3 init"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "DJMax Randomizer Connector", 
;###"UUID": "com.gothiciii.djmax.randomizer.first",
;###"DisableAutomaticStates": true
;###},
;###{
;###"Name": "DJMaxRandomizer - 2/3", 
;###"States": [
;###{
;###"TitleAlignment": "middle", 
;###"FontSize": "8",
;###"Title":"2/3 init"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "DJMax Randomizer Connector", 
;###"UUID": "com.gothiciii.djmax.randomizer.second"	
;###},
;###{
;###"Name": "DJMaxRandomizer - 3/3", 
;###"States": [
;###{
;###"TitleAlignment": "middle", 
;###"FontSize": "8",
;###"Title":"3/3 init"
;###},
;###{
;###"TitleAlignment": "middle", 
;###"FontSize": "12",
;###"Title":"3/3 init"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "DJMax Randomizer Connector", 
;###"UUID": "com.gothiciii.djmax.randomizer.third"	
;###}
#NoTrayIcon
#SingleInstance Off
#include ..\lib\json.ahk
pathtoexe:="C:\AHK\DJMax\DJMaxRandomizer.exe"
if A_Args.Length<4
	ExitApp
try %A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_djmax_randomizer_first(context, event, longcontext, *){
if event="willAppear" or event="SystemDidWakeUp"
	CreateJSON_Answer(context, "DJ\n\nM\na\nx", "..\Icons\DJMax\0_ostar_@2x.png")
else 
	if event="keyDown" and longcontext
		com_gothiciii_djmax_randomizer_second(context, event, longcontext)
}

com_gothiciii_djmax_randomizer_second(context, event, allcontext, *)
{
	If event="keyDown"
	{
		if not WinExist("DJMax Respect V Freeplay Randomizer by GothicIII")
			try Run(pathtoexe)
		while ProcessExist("DJMaxRandomizer.exe") and A_Index<40
			if WinExist("DJMax Respect V Freeplay Randomizer by GothicIII")
				break
			else
				sleep 250
		if hwnd:=WinExist("DJMax Respect V Freeplay Randomizer by GothicIII")
		{
			SendData(allcontext "_" A_Args[1], hwnd)
			WinActivate("DJMax Respect V Freeplay Randomizer by GothicIII")
		}
		else 
			ExitApp
	}
	else if event="willAppear" or event="SystemDidWakeUp"
		CreateJSON_Answer(context, "Respect\nV", "..\Icons\DJMax\0_ostar_@2x.png")
}

com_gothiciii_djmax_randomizer_third(context, event, longcontext, *)
{
	if event="willAppear" or "SystemDidWakeUp"
		CreateJSON_Answer(context, "Random\ni\nz\ne\nr", "..\Icons\DJMax\0_ostar_@2x.png")
	if event="keyDown" and longcontext
		com_gothiciii_djmax_randomizer_second(context, event, longcontext)
}
