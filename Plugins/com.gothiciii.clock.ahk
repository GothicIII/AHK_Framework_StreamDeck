;###{
;###"Icon": "Icons/clock", 
;###"Name": "DigitalClock", 
;###"States": [
;###{
;###"TitleAlignment": "middle", 
;###"FontSize": "11"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "Shows a simple clock", 
;###"UUID": "com.gothiciii.clock"
;###}
#NoTrayIcon
#include ..\lib\json.ahk
if A_Args.Length<4
	ExitApp
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_clock(context,event,*)
{
	while (WinExist("ahk_id" A_Args[1]))
	{	
		CreateJSON_Answer(context, A_Hour "\n" A_Min "\n" A_Sec, "")
		sleep 1000
	}
}