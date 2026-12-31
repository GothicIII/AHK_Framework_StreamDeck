;###{
;###"Icon": "Icons/Razer/battery_unknown_@2x", 
;###"Name": "Razer battery status - mouse", 
;###"States": [
;###{
;###"Image": "Icons/Razer/battery_unknown_@2x",
;###"Title": "Battery Indicator",
;###"TitleAlignment": "bottom", 
;###"FontSize": "8"
;###}
;###],
;###"UserTitleEnabled": false,	  
;###"SupportedInMultiActions": false,
;###"Tooltip": "Show battery of razer devices", 
;###"UUID": "com.gothiciii.razer.battery"
;###},
;###{
;###"Icon": "Icons/Razer/battery_unknown_@2x", 
;###"Name": "Razer battery status - keyboard", 
;###"States": [
;###{
;###"Image": "Icons/Razer/battery_unknown_@2x",
;###"Title": "Battery Indicator",
;###"TitleAlignment": "bottom", 
;###"FontSize": "8"
;###}
;###],
;###"UserTitleEnabled": false,	  
;###"SupportedInMultiActions": false,
;###"Tooltip": "Show battery of razer devnames", 
;###"UUID": "com.gothiciii.razer.battery.kb"
;###}
#SingleInstance Off
#NoTrayIcon
#include ..\lib\json.ahk
if A_Args.Length<4
	ExitApp
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_razer_battery_kb(context,event,devtype){
	razer_batterystats_loop(context,event,0x2, "Razer BlackWidow V4 Pro 75%")
}

com_gothiciii_razer_battery(context,event,devtype){
	razer_batterystats_loop(context,event,0x1, "Razer Basilisk V3 Pro")
}

;loop for getting log data, managing updates and forward them to main
razer_batterystats_loop(context,event,devtype,devname)
{
	;must end with '\'
	path:= A_Temp "\..\Razer\RazerAppEngine\User Data\Logs\", logdata:=Map()
	while (WinExist("ahk_id" A_Args[1]))
	{
		if !logdata.has(devname) or !logdata[devname].Has("try") or logdata[devname].Get("try")>10
			logdata.Set(devname, CreateMapdataAllLogs(path, devname, context, logdata.Has(devname)))
		else 
			logdata:=UpdateMapData(path, logdata, devname)
		if logdata[devname].Get("batstatus")=1
		{
			if ChargingAnim.running=0
			{
				obj:=ChargingAnim(context,logdata[devname].Get("batlvl"))
				obj.startanim()
			}
		}
		else if ChargingAnim.running=1
			obj.stopanim()
		if WinExist("ahk_id" A_Args[1])
			try Postmessage(0x5555,logdata[devname]["batlvl"] * 0x10 + logdata[devname]["try"], devtype * 0x10 + logdata[devname]["batstatus"])
		;try FileAppend(A_MM "." A_DD "._" A_Hour ":" A_Min ":" A_Sec "; " logdata[devname]["try"] " : " devname " : " logdata[devname]["filename"] " : " logdata[devname]["batlvl"] "; " logdata[devname]["timestamp"] ", charge? " logdata[devname]["batstatus"] "`n","F:\RazerBat.log")
		; NICHT VERGESSEN!
		Sleep 20000
		
	}
	Return
}

; Parses all logfiles newer than 24 hrs, inits logdata
; Currently no failsafe if no data is collected
CreateMapdataAllLogs(path, device, context, firstrun)
{
	logdataentry:=Map("timestamp",0), cnt:=Random(1,12)
	Loop Files, path "*.log"
	{	
		if cnt>12
			cnt:=1
		if A_LoopFileTimeModified<A_Now-1000000
			continue
		data:=ReadLatestLine(A_LoopFileName, path, device)
		if data.Has("timestamp") and data["timestamp"]>logdataentry.Get("timestamp")
			logdataentry.Set("timestamp",data["timestamp"],"batstatus",data["batstatus"],"batlvl",data["batlvl"],"filename",A_LoopFileName,"try",0,"debug",data["debug"])
		; Try to minimize CPU spikes
		if WinExist("ahk_id" A_Args[1]) and !firstrun
		{
			CreateJSON_Answer(context, "Loading...", "..\Icons\Loading_" cnt++ ".png")
			Sleep 150
		}
	}
	Return logdataentry
}

; Called from main. 
RazerBatteryUpdate(context, data, *)
{
	;reload
	data:=strsplit(data,"_")
	png_suffix := ""
	if data[1]=0x1
		data[1]:="Basilisk\nV3-Pro"
	else if data[1]=0x2
		data[1]:="BlackWidow\nV4-Pro"
	if data[2]>>4 < 25
		png_prefix := "battery0"
	else if data[2]>>4 < 50
		png_prefix := "battery50"
	else if data[2]>>4 < 75
		png_prefix := "battery75"
	else 
		png_prefix := "battery100"
	if (data[3] & 0xF) = 0x1
		png_suffix := "_chrg"
	if (data[3] & 0xF) > 0x1
		png_prefix := "battery", png_suffix := "_unknown"
	; not charging
	if (data[3] & 0xF) != 0x1
		ConstructJson(context,"setImage",Map("image","Icons/Razer/" png_prefix png_suffix "_@2x.png"))
	ConstructJson(context,"setTitle",Map("title","\n" ((data[3] & 0xF)>1?"~":"") data[2]>>4 " %\n" . "\n\n" data[1]))
}

; Parses logfile for data and returns logdata map.
ReadLatestLine(curlogfile, path, device)
{
	logdata_new:=Map()
	try logfile:=FileRead(path curlogfile)
	catch
		Return logdata_new
	;Searches for model of razer device
	ankerpos := InStr(logfile, '"productName":{"en":"' device,0,-1)
	if ankerpos=0
		Return logdata_new
	ankerpos+=2
	beginpos := InStr(logfile, '`n',1,ankerpos,-1)
	endpos := InStr(logfile, '`n',1,ankerpos,+1)	
	timestamp := StrReplace(SubStr(logfile, beginpos+2,19),"/")
	timestamp := StrReplace(timestamp,":")
	timestamp := StrReplace(timestamp," ")
	modelend := InStr(logfile, '"',1,ankerpos+19,+1)
	; Model name
	; model := SubStr(logfile, ankerpos+19,modelend-ankerpos-19)
	; Battery Status
	chargepos:=InStr(logfile,'chargingStatus":"',1,ankerpos,+1)+17
	if chargepos=17
		Return logdata_new
	chargeend:=InStr(logfile,'"',1,chargepos,+1)
	chargestatus := SubStr(logfile,chargepos,chargeend-chargepos)
	if chargestatus="Charging"
		chargestatus:=1
	else if chargestatus="Off"
		chargestatus:=2
	else
		chargestatus:=0
	batlvlpos := InStr(logfile, 'level":',1,modelend,+1)+7
	loop parse SubStr(logfile,batlvlpos,4)
		{
		if A_Loopfield~="[0-9]"
			continue
		batend:=A_Index-1
			break
		}
	batlvl:=SubStr(logfile,batlvlpos,batend)
	logdata_new.Set("timestamp",timestamp,"batstatus",chargestatus,"batlvl",batlvl,"filename",curlogfile,"debug", "`nbeg:" beginpos "`nank:" ankerpos "`nend:" endpos)
	Return logdata_new
}

; Fetches new logdata from last known logfile.
; Increments 'try' if getting no new data 
UpdateMapData(path, logdata, device)
{
	data:=ReadLatestLine(logdata[device].Get("filename"), path, device)
	if !data.has("timestamp") or !logdata.has(device)
		Return logdata	
	if data["timestamp"]>logdata[device].Get("timestamp")
		logdata.Set(device,Map("timestamp",data["timestamp"],"batstatus",data["batstatus"],"batlvl",data["batlvl"],"filename",logdata[device]["filename"],"try",0))
	else if data["timestamp"]=logdata[device].Get("timestamp")
		logdata[device].Set("try",logdata[device].Get("try")+1)
	Return logdata
}

class ChargingAnim
{
	static running:=0
	__New(context, batlvl)
	{
		this.process:=ObjBindMethod(this, "animloop")
		this.context:=context
		this.batlvl:=batlvl
		this.sleeptime:=1500
	}
	
	startanim()
	{
		ChargingAnim.running:=1
		; Need to calculate loop duration else main thread will be interrupted and halts data collection
		SetTimer(this.process, (5-this.batlvl//25+1)*this.sleeptime)
	}
	
	stopanim()
	{
		ChargingAnim.running:=0
		SetTimer(this.process, 0)
	}
	
	animloop()
	{
		loop maxcnt:=5-this.batlvl//25
		{
			ConstructJson(this.context,"setImage",Map("image","Icons/Razer/battery" (5-maxcnt)*25 "_chrg_@2x.png"))
			maxcnt--
			sleep this.sleeptime
		}
	}
}