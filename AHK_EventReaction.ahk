;Never use Msgbox, it halts execution of main thread - maybe sendmassage set timeout to -1
;This EventReaction manages variables of plugins and sends data to let main execute the plugins. 
;It sends execution signal (and params) of plugins to main
Persistent
#SingleInstance Force
#NoTrayIcon
#include lib\json.ahk
#include lib\shared_functions.ahk

;ToDo:
; Close proc on disappear/disconnect?
; re-implement long push for Encoder/Keypad
; Rewrite main exec for startup
; Events not forwarded: DeviceDidConnect

OnMessage(0x004A,ResolveEvent)
minimalg := Gui("+Disabled +Owner" A_ScriptHwnd)
minimalg.Show("X-10000 Y-10000")

ResolveEvent(wParam, lParam, *)
{
	data:=StrSplit(StrGet(NumGet(lParam, 2*A_PtrSize, "Ptr")),"`n"), sendstr:=""
	if data.length<3
	{
		Msgbox("Missing param" data[1])
		Return
	}
	; default modification of events. Pluginspecific modifications made further down
	switch(data[2])
	{
		; Initialization appears here. Do not send exec!
		Case "willAppearF":
			plugin_info(data[1], data[3], data[4])
			if SubStr(data[3],1,30)="com.gothiciii.djmax.randomizer"
				if SubStr(data[3],-3)="rst"
					plugin_Info.djcon[1]:=data[1]
				else if SubStr(data[3],-3)="ond"
					plugin_Info.djcon[2]:=data[1]
				else if SubStr(data[3],-3)="ird"
					plugin_Info.djcon[3]:=data[1]
			Return
		Case "willAppear":
			; Checks if plugin is a tile or a dial.
			if plugin_info.GetItem(data[1], "controller")="Encoder"
			{
				ticks:=plugin_Info.GetItem(data[1], "ticks")
				SetFeedback(data[1], Map("bar2",ticks))
				data[2]:="willAppearE", data.push(ticks)
			}
			else
				data[2]:="willAppear"
		Case "dialRotate":
			ResolveDialRotate(data[1],data[2],data[3],data[4])
			Return
		Case "keyUp":
			if SubStr(data[3],1,-4)!="com.gothiciii.nvsmi.pwrstat"
				Return
		;List of events to pass down
		Case "dialUp","keyDown","dialDown","willDisappear":
		Default:
			Return
	}
	
	; Plugin specific modifications made here
	switch(data[3])
	{
		Case "com.gothiciii.djmax.randomizer.first","com.gothiciii.djmax.randomizer.second","com.gothiciii.djmax.randomizer.third":
			data.push(plugin_Info.djcon[1] "_" plugin_Info.djcon[2] "_" plugin_Info.djcon[3])
		Case "com.gothiciii.kill":
			if data[2]="keyDown"
				data[3]:="kill_exec"
		Case SubStr(data[3],1,-4)="com.gothiciii.nvsmi.pwrstat":
			static obj:=""
			if data[2]="keyDown"
				obj:=incdec_gpu_pwrlimit(data[3]), obj.start
			else if data[2]="keyUp"
			{
				obj.stop
				for con in plugin_Info.GetConsFromUUID(subStr(data[3],1,-4))
					if plugin_Info.plugindata[con].Get("controller")="Keypad"
						data[1]:=con, data[2]:="willAppear", data[3]:=Substr(data[3],1,-4)
			}
		Case "com.gothiciii.nvsmi.pwrstat":
			if data[2]="dialUp"
			{
				; needed to sync dialDown with dialRotate, wait is important
				sleep 500
				nvsmi:=nvsmi_pwrstat(), ticks:=nvsmi.Get()
				plugin_Info.SetItem(data[1],"ticks", ticks)
				
			}
			else if data[2]="willDisappear"
				plugin_Info.SetItem(data[1],"ticks", 15), data.push(4)
	}
	SendData(data[1] "`n" data[2] "`n" data[3] (data.Has(4)?"`n" data[4]:""),,1)
}

; basicly sets up "ticks" value and send it to the plugin
ResolveDialRotate(context, event, uuid, tick)
{
	static obj:=WaitFordialRotationStop(context,uuid)
	min:=0, max:=100, step:=1, suff:=""
	Switch(uuid)
	{
		Case "com.gothiciii.debugs":
			min:=15, max:=45
		Case "com.gothiciii.nvsmi.pwrstat":
			min:=15, max:=45, suff:=" W"
	}
	curt:=plugin_info.GetItem(context,"ticks")
	curt+=tick*step
	if curt<min
		curt:=min
	else if curt>max
		curt:=max
	plugin_info.SetItem(context,"ticks", curt)
	if uuid="com.gothiciii.nvsmi.pwrstat" and !WaitFordialRotationStop.running
		obj.start()
	; don't send back dialRotate to plugin, mouse will show annoying loadcircle every tick
	SetFeedback(context, Map("bar2",curt, "title", curt*10 suff))
}

; exec keydown. Plugin must support long push. May use param for that
ResolveKeyDown(context, event, uuid, data:="")
{
	SendData(context "`n" event "`n" uuid "`n" data,,1)
}

;
class plugin_info
{
	static plugindata := Map(), djcon:=["","",""]
	__New(context, uuid, contrl)
	{
		if !plugin_info.plugindata.has(context)
			plugin_info.plugindata.set(context,Map("uuid",uuid,"controller",contrl,"ticks",0))
		else
			plugin_info.plugindata[context].Set("uuid", uuid)
	}
	
	; returns all found context strings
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
	static GetItem(context, var)
	{
		if plugin_info.plugindata.has(context) and plugin_info.plugindata[context].has(var)
			return plugin_info.plugindata[context].Get(var)
	}
	static GetItems(context)
	{
		itemstr:=""
		for item in plugin_info.plugindata[context]
			itemstr.=item ":::" plugin_info.plugindata[context].Get(item) "`n"
		Return itemstr
	}
	static ReturnMap()
	{
		return plugin_info.plugindata
	}
	static SetItem(context, var, val)
	{
		plugin_info.plugindata[context].Set(var, val)
	}
}

class WaitFordialRotationStop
{
	static running:=0
	__New(context, uuid)
	{
		this.process:=ObjBindMethod(this, "run")
		this.context:=context
		this.uuid:=uuid
		this.count:=0
	}
	start()
	{
		this.val:=plugin_Info.plugindata[this.context].Get("ticks")
		WaitFordialRotationStop.running:=1
		sleep 50
		SetTimer this.process, 10
	}
	run()
	{
		curval:=plugin_Info.plugindata[this.context].Get("ticks")
		if this.val=curval
		{
			if this.count=10
			{
				SetTimer this.process, 0
				SendData(this.context "`nwillAppearE`n" this.uuid "`n" this.val,,1)
				nvsmi:=nvsmi_pwrstat(), nvsmi.Set(this.val)
				WaitFordialRotationStop.running:=0, this.count:=0
			}
			else
				this.count++
			sleep 50
		}
		else
			this.val:=curval, this.count:=0
	}
}

; For whatever reason the classobj was missing for keyUp when initialized from keyDown
class incdec_gpu_pwrlimit
{
	__New(plugin)
	{
		this.incdec:=SubStr(plugin,-3)
		this.plugin:=SubStr(plugin,1,-4)
		this.process:=ObjBindMethod(this, "run")
		this.nvsmi:=nvsmi_pwrstat()
		this.delay:=75
	}
	start()
	{
		this.cpl:=this.nvsmi.Get()
		this.context:=plugin_info.GetConsFromUUID(this.plugin)
		if this.context
			SetTimer this.process, 10
	}
	stop()
	{
		;let run() finish at least once
		sleep this.delay
		SetTimer this.process, 0
		this.nvsmi.Set(this.cpl)
	}
	run()
	{
		if this.incdec="inc" and this.cpl<45
			this.cpl+=1
		else if this.incdec="dec" and this.cpl>15
			this.cpl-=1
		; Does only update button
		for con in this.context
			SendData(con "`nwillAppear`n" this.plugin "`n" this.cpl,,1)
		sleep this.delay
	}
}