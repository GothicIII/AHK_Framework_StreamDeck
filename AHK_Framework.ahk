; Version v.5.0.26.12.30
; by GothicIII
; AHK Framework referred as 'main'
; -Communicates over websocket with Streamdeck API
; -Decides execution of plugins
; -Informs EventReaction (if neccessary) about current events
; -Listens to exec signal with params from EventReaction

; TODO resolve longkeypress
#NoTrayIcon
#include lib\StreamDecklib.ahk
#include lib\json.ahk
#include lib\AHKC_functions.ahk
#include lib\shared_functions.ahk

try
	port := A_Args[2], pluginUUID := A_Args[4], registerevent := A_Args[6]
catch
{
	Msgbox("Please do not run this program directly!`n")
	ExitApp
}

Monitor:=WebSocketEx("ws://127.0.0.1:" port)
class WebSocketEx extends basic_WebSocket
{
	OnMessages(Event)
	{	
		static keydowntime, obj
		longkeypress:=0
		;Do there safety checks
		jsonobj := JSONToMap(Event.data)
		if jsonobj["event"]="keyDown"
			keydowntime:=A_Tickcount
		if jsonobj["event"]="keyUp"
			longkeypress:=(A_Tickcount - keydowntime) // 250
		;Refresh all plugins without informing EventReaction
		if jsonobj["event"]="DeviceDidConnect" ;or jsonobj["event"]="SystemDidWakeUp"
		{	
			for plugin in plugin_Info.plugindata
				;FileAppend(plugin ":" plugin_Info.plugindata.has(plugin) ", " ProcessExist(plugin_Info.plugindata[plugin].Get("pid")) ", " jsonobj["event"] ", " plugin_Info.plugindata.count "`n","F:\Streamdeck.log")
				if plugin_Info.plugindata.has(plugin) and !ProcessExist(plugin_Info.plugindata[plugin].Get("pid")) and plugin!="RazerBatteryUpdate"
					ExecPlugin(plugin, "DeviceDidConnect", plugin_Info.plugindata[plugin].Get("uuid"))
			Return
		}
		if jsonobj["event"]="DeviceDidDisconnect"
		{
			;may close all opened process - not sure if neccessary
			Return
		}
		else if jsonobj["event"]="titleParametersDidChange"
			Return 
		else if jsonobj.Has("action") and jsonobj.Has("context") and jsonobj.Has("event") and jsonobj["payload"].Has("controller")
		{
			; not bothering with watchdog
			if !plugin_info.plugindata.Has("AHK_EventReaction")
			{
				if FileExist(A_Scriptdir "\AHK_EventReaction.exe")
					Run(A_Scriptdir "\AHK_EventReaction.exe " monitor.hwnd " startup",,,&pid)
				else
					Run(A_Scriptdir "\AutoHotkey64.exe AHK_EventReaction.ahk " monitor.hwnd " startup",,,&pid)
				plugin_info("AHK_EventReaction", "AHK_EventReaction", pid)
			}
			; first run
			if jsonobj["event"]="willAppear" and !plugin_Info.plugindata.Has(jsonobj["context"])
			{
				PushEvent(jsonobj["context"], "willAppearF", jsonobj["action"], jsonobj["payload"].Get("controller"))
				ExecPlugin(jsonobj["context"], "willAppear", jsonobj["action"],, jsonobj["payload"].Get("controller"))
				Return
			}
			; Pushes ticks var to EventReaction
			extra:=""
			if jsonobj["event"]="dialRotate" and jsonobj["payload"].has("ticks")
				extra:=jsonobj["payload"].Get("ticks")
			PushEvent(jsonobj["context"], jsonobj["event"], jsonobj["action"], extra )
		}
	}
}

ExecPlugin(context, event, uuid, extra:="", contrl:="")
{
	;FileAppend(event "," uuid "," extra "`n","F:\Streamdeck.log")
	functionname:=strreplace(uuid,".","_"), updatepid:=1
	Switch uuid
	{
		Case "com.gothiciii.debugs":
			filename:=uuid
		Case "com.gothiciii.djmax.randomizer.first":
			filename:="com.gothiciii.djmax.randomizer"
		Case "com.gothiciii.djmax.randomizer.second":
			filename:="com.gothiciii.djmax.randomizer"
		Case "com.gothiciii.djmax.randomizer.third":
			filename:="com.gothiciii.djmax.randomizer"
		Case "com.gothiciii.nvsmi.pwrstat.dec":
			filename:="com.gothiciii.nvsmi.pwrstat"
		Case "com.gothiciii.nvsmi.pwrstat.inc":
			filename:="com.gothiciii.nvsmi.pwrstat"
		Case "kill_exec":
			filename:="com.gothiciii.kill"
			if event="keyDown"
				event:="kill"
		Case "com.gothiciii.razer.battery.kb":
			filename:="com.gothiciii.razer.battery"
		Case "RazerBatteryUpdate":
			filename:="com.gothiciii.razer.battery"
			updatepid:=0
		Case "com.gothiciii.runbuttonls":
			filename:="com.gothiciii.runbutton"
		Default:
			filename:=uuid
	}
	if event="keyDown" or event="willAppear" or event="willDisappear"
		ProcessClose(plugin_info.GetPid(context))
	if event="willAppear" and contrl="Encoder"
		event:="willAppearE"
	Run(A_Scriptdir "\AutoHotkey64.exe plugins\" filename ".ahk " monitor.hwnd " " context " " event " " functionname " " extra,,,&pid)
	if updatepid
		plugin_info(context, uuid, pid)
	
}

; Sends information to AHK_EventReaction
PushEvent(context, event, uuid, data:="")
{
	;If ER is not available close connection, and restart 
	while !(hwnd:=WinExist("AHK_EventReaction ahk_class AutoHotkeyGUI")) and A_Index<10
		sleep 250
	if hwnd
		SendData(context "`n" event "`n" uuid (data?"`n" data:""), hwnd)
	else
		monitor.OnClose("Exit")
}

;Need definitely switch to context for the id of the plugin. Will get problematic if plugins are used multiple times
; Problem: die maps für razerbattery werden geleert.
class plugin_info
{
	static plugindata := Map()
	__New(context, uuid, pid)
	{
		if uuid="RazerBatteryUpdate" or !uuid
			Return
		if !plugin_info.plugindata.has(context)
			plugin_info.plugindata.set(context,Map("uuid",uuid,"pid",pid,"ticks",0))
		else
			plugin_info.plugindata[context].Set("uuid", uuid,"pid",pid)
	}
	static GetConsFromUUID(uuid)
	{
		context:=[]
		for contextstr in plugin_info.plugindata
		{
			if plugin_Info.plugindata[contextstr].Get("uuid")=uuid
				context.push(contextstr)
		}
		return context 
	}
	static GetPid(context)
	{
		if plugin_info.plugindata.has(context) and plugin_info.plugindata[context].has("pid")
			return plugin_info.plugindata[context].Get("pid")
	}
}
