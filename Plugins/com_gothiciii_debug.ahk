;###{
;###"Icon": "", 
;###"Name": "Debug Tool", 
;###"Controllers": ["Keypad", "Encoder"],
;###"Encoder": {
;###"background": "touchscreen-background",
;###"layout": "$B1",
;###"TriggerDescription": {
;###"Push": "Play / Pause",
;###"Rotate": "Adjust Volume",
;###"Touch": "Play / Pause",
;###"LongTouch": "Skip Track"
;###}
;###},
;###"States": [
;###{
;###"TitleAlignment": "bottom", 
;###"FontSize": "8"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "Helps developing tiles", 
;###"UUID": "com.gothiciii.debug"
;###}
; to register dialchange, count ticks with dialrotate
; Problem: When does it register the change? run loop? 
#NoTrayIcon
#SingleInstance Force
#include ..\Lib\json.ahk
if A_Args.Length<4
	ExitApp
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_debug(context,event,eventdata)
{				;"payload":{"controller":"Encoder","coordinates":{"column":3,"row":0},"isInMultiAction":false,"resources":{},"settings":{},"state":0,"title":"","titleParameters":{"fontFamily":"","fontSize":8,"fontStyle":"","fontUnderline":false,"showTitle":true,"titleAlignment":"bottom","titleColor":"#ffffff"}}
	;SendData('{"context":"' context '","event":"setSettings","payload":{"settings":{"fontSize":"10"}}}')
	if event="DialDown"
		Msgbox
		;ReceiveSettings(context)
		
	if event="dialRotate"
	{
		;not implemented yet
		;tick:=
		;SetFeedback(context,Map("bar2","5"))
	}
		
	else
		Msgbox(context "`n" event "`n" eventdata)
	;if eventdata
	;{
		;data:=GetSettingsFromEventData(eventdata)
		;data.Set("fontsize","12")
	;	try data.delete("fontsizes")
		;SaveSettings(context, data)
	;}
	;SetFeedback(context)
	
}

SetFeedBack(context,mapdata)
{
	json:='{"action":"com.gothiciii.debug","context":"' context '","event":"setFeedback","payload":{"bar2":"6"}}'
	SendData(json)
}

;Format varmap: 'Map("var1","val1",...)'
SaveSettings(context, varmap)
{
	SendData('{"action":"com.gothiciii.debug","context":"' context '","event":"setSettings","payload":{' hMaptoJSONStr(varmap) '}}')
}

GetSettingsFromEventData(eventd)
{
	Return JsonToMap(eventd)["payload"]["settings"]=""?Map():JsonToMap(eventd)["payload"]["settings"]
}

; Creates a Map object from a json String, so objects can be set/get.
; Should fail on String attributes containing ":" or "{" or "}"
JSONToMap(jsonstring)
{
	;new
	jsonstring := strreplace(jsonstring,chr(34))
	jsonstring := strreplace(jsonstring,"{}")
	jsonstring := strreplace(jsonstring,":,",':empty,')

	;old
	;jsonstring := strreplace(jsonstring,chr(34))
	;empty variables
	;jsonstring := strreplace(jsonstring,"{}")
	;remove leading '{' and trailng '}'
	
	
	
	Return hCreateMapNew(strsplit(substr(jsonstring,2,-1),[",",":"],""))
}

; recursive helper function to create a Map object from a JSON-String
; Needs clean json, no spaces between vars Version 2 with proper recursive Maps
hCreateMapNew(StrArr)
{
	mapobj:=Map()
	static abspos:=1
	while(StrArr.length>0)
	{
		if SubStr(StrArr[2],1,1)="{" 
		{
			mapobj.Set(LTrim(StrArr.RemoveAt(1),"{"), hCreateMapNew(StrArr))
			if StrArr.Length=0
				break
			StrArr.RemoveAt(1,StrArr.Length-abspos)
		}
		else if SubStr(StrArr[2],-1,1)="}"
		{
			mapobj.Set(LTrim(StrArr[1],"{"), StrArr[2]:=RTrim(StrArr[2],"}"))
			StrArr.RemoveAt(1,2)
			break
		}
		else
		{
			mapobj.Set(LTrim(StrArr[1],"{"), StrArr[2]:=RTrim(StrArr[2],"}"))
			StrArr.RemoveAt(1,2)
		}
	}
abspos:=StrArr.Length
Return mapobj
}