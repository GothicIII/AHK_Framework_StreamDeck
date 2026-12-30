OnMessage(0x004A,Receive_WM_Copydata)
OnMessage(0x5555,Refresh_Battery_Data)

Receive_WM_Copydata(wParam, lParam,*)
{
	;getting from plugins
	if wparam=0
			Monitor.Send(StrGet(NumGet(lParam, 2*A_PtrSize, "Ptr")))
	;getting from AHK_EventReaction
	else if wParam=1
	{
		param:=StrSplit(StrGet(NumGet(lParam, 2*A_PtrSize, "Ptr")),"`n")
		ExecPlugin(param[1],param[2],param[3],param.Has(4)?param[4]:"")
	}
}

Refresh_Battery_Data(wParam, lParam, *)
{	
	if (lParam>>4) = 0x1
		plugin:= "com.gothiciii.razer.battery"
	else if (lParam>>4) = 0x2
		plugin:= "com.gothiciii.razer.battery.kb"
	;Don't update PID!
	for con in plugin_info.GetConsFromUUID(plugin)
		ExecPlugin(con, lParam>>4 "_" wParam "_" lParam, "RazerBatteryUpdate")
}