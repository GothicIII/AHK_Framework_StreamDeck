;--- All options are case-sensitive!---
;###{
;###"Icon": "",
;###"Name": "Debug Plugin",
;###"Controllers": ["Encoder","Keypad"],
;###"Encoder": {
;###"layout": "nvmidial.json",
;###"TriggerDescription": {
;###"Push": "Play / Pause",
;###"Rotate": "Adjust Volume",
;###"Touch": "Play / Pause",
;###"LongTouch": "Skip Track"
;###}
;###},
;###"States": [
;###{
;###"Title": "Hellow",
;###"TitleAlignment": "bottom", 
;###"FontSize": "8",
;###"TitleColor": "#ff0000"
;###},
;###{
;###"Title": "Hello World",
;###"TitleAlignment": "middle", 
;###"FontSize": "18",
;###"TitleColor": "#00ff00"
;###}
;###],
;###"UUID": "com.gothiciii.debug",
;###"DisableAutomaticStates": true
;###}
; to register dialchange, count ticks with dialrotate
; Problem: When does it register the change? run loop? 
#NoTrayIcon
#SingleInstance Force
#include ..\Lib\json.ahk
#include ..\Lib\shared_functions.ahk
if A_Args.Length<4
	ExitApp
	
;Msgbox(A_Args[4] "=>" A_Args[2] ":" A_Args[3] ":" (A_Args.Length=5?A_Args[5]:0))
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_debugs(context,event,extra)
{	
	;Examples
	;Ex1: change state (manifest.json)
	; states start with "0"
	;
	;
	;Ex2: Get and SetSettings
	;Must wait for didReceiveSettings event to get eventdata
	;Use AskForSettings() to trigger this event. Any custom options are supported. 
	;if event="DialDown"
	;{
	;	AskForSettings(context)
	;	Return
	;}
	;if eventdata
	;{
	;	data:=GetSettingsFromEventData(eventdata)
	;	data.Set("fontsize","10")
	;	try data.delete("fontsizes")
	;	SaveSettings("com.gothiciii.whatever", context, data)
	;}
	;
	;Ex3: Sets new values for items in the layout. Map contains "keyname","val"
	;SetFeedback("com.gothiciii.whatever", context,Map("bar2","5"))
	;
	;Ex4: Sets new layout
	;SetFeedbackLayout("com.gothiciii.whatever", context,Map("layout","jsonname or buildin"))
}

