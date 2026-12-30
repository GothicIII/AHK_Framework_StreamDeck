;###{
;###"Icon": "Icons/DS4Windows", 
;###"Name": "DS4Windows", 
;###"States": [
;###{
;###"Image": "Icons/DS4Windows",
;###"TitleAlignment": "bottom", 
;###"FontSize": "11"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "Runs DS4Windows", 
;###"UUID": "com.gothiciii.runbutton"
;###},
;###{
;###"Icon": "Icons/LosslessScaling", 
;###"Name": "LosslessScaling", 
;###"States": [
;###{
;###"Image": "Icons/LosslessScaling",
;###"TitleAlignment": "bottom", 
;###"FontSize": "11"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "Runs Lossless Scaling", 
;###"UUID": "com.gothiciii.runbuttonls"
;###}
#NoTrayIcon
#SingleInstance Off
#include ..\lib\json.ahk
if A_Args.Length<4
	ExitApp
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_runbutton(context,event,state,*)
{
	png:="..\Icons\DS4Windows.png"
	if event="KeyDown"
		if !ProcessExist("DSX.exe")
			run("D:\SteamLibrary\steamapps\common\DSX\DSX.exe")
		else
			ProcessClose("DSX.exe")	
	if ProcessExist("DSX.exe")
		png:="..\Icons\DS4Windows_run.png"
	CreateJSON_Answer(context,"DSX",png,0)
}

com_gothiciii_runbuttonls(context,event,state,*)
{
	png:="..\Icons\LosslessScaling.png"
	if event="KeyDown"
		if !ProcessExist("LosslessScaling.exe")
			run("D:\SteamLibrary\steamapps\common\Lossless Scaling\LosslessScaling.exe",,"Min")
		else
			ProcessClose("LosslessScaling.exe")	
	if ProcessExist("LosslessScaling.exe")
		png:="..\Icons\LosslessScaling_run.png"
	CreateJSON_Answer(context,FormatStrForSDTile("Lossless Scaling",8),png,0)
}