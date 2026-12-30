;Version 1.1.23.05.17
; - Performance fix: Removed unneccessary loops from hCreateMap
; - Fixed Error messages when Stream Deck Software is closed
;Version 1.0.23.01.13
; Basic libraries to communicate with the StreamDeck Software
; Implemented: Base64 encoding for sending an image, websocket creation/communication, JSON<=>Map converter functions.
; 
; ToDo:
; - Better Error handling
; - Send Icon function
; - more robust function especially for JSON=>Map

; must be used with an OnMessage() function. Please use class WebSocketEx extends basic_WebSocket{} to write the function
class basic_WebSocket
{
	; creates invisible GUI, runs a browser instance and creates a generated website to run JS code.
	__New(WS_URL)
	{	
		Webbrowser := Gui("+Disabled +Owner" A_ScriptHwnd)
		Webbrowser.Add("ActiveX",, "Shell.Explorer").value
		webpage := Webbrowser.Add("ActiveX",, "Shell.Explorer").value
		webpage.navigate("about:<!DOCTYPE html><meta http-equiv='X-UA-Compatible' content='IE=edge'><body></body>")
		Webbrowser.Show("X-10000 Y-10000" )	
		Webbrowser.Add("Text",,webbrowser.hwnd)
		this.document:=webpage.document
		this.document.parentWindow.ahk_event := this._Event.Bind(this)
		this.document.parentWindow.ahk_ws_url := WS_URL
		this.hwnd := Webbrowser.hwnd
		; creates a new element with JS code to connect to a websocket. Notifies ahk about events.
		Script := this.document.createElement("script")
		Script.text := "ws = new WebSocket(ahk_ws_url);`n"
		. "ws.onopen = function(event){ahk_event('Open', event);};`n"
		. "ws.onclose = function(event){ahk_event('Close', event);};`n"
		. "ws.onerror = function(event){ahk_event('Error', event);};`n"
		. "ws.onmessage = function(event){ahk_event('Messages', event);};`n"
		loop
			try
			{
				this.document.body.appendChild(Script)
				break
			}
			catch
			{
				if A_Index>20
				{
					Msgbox("Webbrowser could not be spawned in time! Execution impossible!")
					ExitApp
				}
				sleep 50
			}
	}
	
	; Passes all websocket events further
	_Event(EventName, Event)
	{
	; uncomment for debugging MassageEvents, try is really important here for whatever reason
	;Msgbox EventName
	;try FileAppend("TRYING------ " EventName Event.data "---------`n`n", "F:\StreamDeck.log")
		try this.%"On" . EventName%(Event)
	}
	
	OnError(Event)
	{
		; I think it does not end clean when process is killed
		;try FileAppend("ERROR :( - " Event.data "`n", "F:\StreamDeck.log")
	}
	
	OnClose(Event)
	{	
		;Close every plugin+ER
		for plugin in plugin_info.plugindata
			if ProcessExist(pid:=plugin_info.GetPid(plugin))
				ProcessClose(pid)
		ExitApp
	}
	
	OnOpen(Event)
	{
		this.Send('{"event":"' . registerevent . '","uuid":"' . pluginUUID . '"}')
	}
	
	; sends a String to the websocket
	Send(Data)
	{
		this.document.parentWindow.ws.send(Data)
	}	
}