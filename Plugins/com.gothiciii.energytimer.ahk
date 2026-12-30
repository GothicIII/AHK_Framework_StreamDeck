;###{
;###"Icon": "", 
;###"Name": "EnergyTimer", 
;###"States": [
;###{
;###"TitleAlignment": "middle", 
;###"FontSize": "11"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "Counts up until an event is triggered", 
;###"UUID": "com.gothiciii.energytimer"
;###}
#NoTrayIcon
#include ..\lib\json.ahk
#include ..\lib\stdtovarlib.ahk
if A_Args.Length<4
	ExitApp
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_energytimer(context,event,*)
{
	if event="KeyDown"
		Msgbox(stdouttovar("powercfg /requests").Output)
	hr:=0,minute:=0,sec:=0
	while (WinExist("ahk_id" A_Args[1]))
	{	
		if sec=60
			minute++, sec:=0
		if minute=60
			hr++, minute:=0
		CreateJSON_Answer(context, format("{:02d}", hr) ":" format("{:02d}", minute) ":" format("{:02d}", sec),"")
		sec++
		sleep 1000
	}
}