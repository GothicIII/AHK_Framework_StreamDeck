;###{
;###"Icon": "",
;###"Name": "crtl GPU Power",
;###"Controllers": ["Encoder","Keypad"],
;###"Encoder": {
;###"layout": "Layouts/nvmidial.json"
;###},
;###"States": [
;###{
;###"Image": "",
;###"TitleAlignment": "middle", 
;###"FontSize": "16"
;###}
;###],
;###"UserTitleEnabled": false,	  
;###"SupportedInMultiActions": false,
;###"Tooltip": "Show Powerlimit for primary Nvidia GPU", 
;###"UUID": "com.gothiciii.nvsmi.pwrstat"	
;###},
;###{
;###"Icon": "Icons/Minus",
;###"Name": "NV GPU decrease Powerlimit",
;###"States": [
;###{
;###"Image": "Icons/Minus",
;###"TitleAlignment": "middle", 
;###"FontSize": "16"
;###}
;###],
;###"UserTitleEnabled": false,	  
;###"SupportedInMultiActions": false,
;###"Tooltip": "Decrease Powerlimit for primary Nvidia GPU", 
;###"UUID": "com.gothiciii.nvsmi.pwrstat.dec"
;###},
;###{
;###"Icon": "Icons/Plus",
;###"Name": "NV GPU increase Powerlimit",
;###"States": [
;###{
;###"Image": "Icons/Plus",
;###"TitleAlignment": "middle", 
;###"FontSize": "16"
;###}
;###],
;###"UserTitleEnabled": false,	  
;###"SupportedInMultiActions": false,
;###"Tooltip": "Increase Powerlimit for primary Nvidia GPU", 
;###"UUID": "com.gothiciii.nvsmi.pwrstat.inc"	
;###}
#NoTrayIcon
#SingleInstance Off
#include ..\lib\json.ahk
#include ..\lib\shared_functions.ahk

if A_Args.Length<4
	ExitApp

%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_nvsmi_pwrstat_inc(*){
}
com_gothiciii_nvsmi_pwrstat_dec(*){
}

com_gothiciii_nvsmi_pwrstat(context,event,extra,*)
{
	nvsmi:=nvsmi_pwrstat()
	; dialrotate must be resolved by AHK_ER, else mouse will sporadic show a circleload every tick
	;if event="dialRotate"
	;	SetFeedback(context, Map("bar2",extra, "title", extra*10 " W"))
	if event="dialDown"
	{
		cpl:=nvsmi.Tgl()
		sleep 50
		UpdateTile(context, cpl, 1)
	}
	else if event="willAppearE" or event="DeviceDidConnect" or event="willDisappear"
	{
		; set init val here, will be 0 from event DeviceDidConnect
		if extra<15
			extra:=15, nvsmi.Set(extra)
		UpdateTile(context, extra, 1)
	}
	else if event="willAppear"
	{
		nvsmi.Set(15)
		UpdateTile(context, 15)
	}
	else if event="keyDown"
	{
		cpl:=nvsmi.Tgl()
		sleep 50
		UpdateTile(context, cpl)
	}
	;else
	;	Msgbox event
}

UpdateTile(context, val, contr:=0)
{
	if val>=40
		png:="Icons/Fire.png"
	else if Between(30,39,val)
		png:="Icons/HighTemp.png"
	else if Between(20,29,val)
		png:="Icons/MiddleTemp.png"
	else
		png:="Icons/LowTemp.png"
	if contr
		SetFeedback(context, Map("bar2",val, "title", val*10 " W", "icon", png))
	else
	{
		ConstructJSON(context, "setImage", Map("image",png))
		ConstructJSON(context, "setTitle", Map("title",val*10 " W"))
	}
	
}