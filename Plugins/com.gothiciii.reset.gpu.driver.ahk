;###{
;###"Icon": "Icons/GPU", 
;###"Name": "Reset GPU", 
;###"States": [
;###{
;###"Image": "Icons/GPU",
;###"Title": "Reset GPU",
;###"TitleAlignment": "bottom", 
;###"FontSize": "6"
;###}
;###],
;###"UserTitleEnabled": false,	  
;###"SupportedInMultiActions": false,
;###"Tooltip": "quickly restart GPU driver", 
;###"UUID": "com.gothiciii.reset.gpu.driver"
;###}
#NoTrayIcon
#include ..\lib\json.ahk
if A_Args.Length<4
	ExitApp
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_reset_gpu_driver(context,event, longkeypress,*)
{
if event="KeyUp"
	if longkeypress>=10 ;equals 2.5secs
	{
		Sendevent "^+#b"
		CreateJSON_Answer(context,"Reset GPU","",1)
	}
	else
		CreateJSON_Answer(context,"Reset GPU","",2)
}