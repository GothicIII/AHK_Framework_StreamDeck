;###{
;###"Icon": "Icons/PCM51", 
;###"Name": "AVR Toggle", 
;###"States": [
;###{
;###"TitleAlignment": "bottom", 
;###"FontSize": "8"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "Switches between Dolby Atmos and PCM5.1", 
;###"UUID": "com.gothiciii.avraudioformat"
;###}

#NoTrayIcon
#include ..\Lib\json.ahk
if A_Args.Length<4
	ExitApp
path:="HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render\"
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_avraudioformat(context, event, *)
{
	(device_uuid:=GetDevUUID())?keyvalinit:=keyval:=SubStr(RegRead(path device_uuid "\Properties", "{fd8a7b27-0b18-4025-ab1c-bdd6b32e1604},2"), 1, 18):OnErrorOut(context, event, "Device unknown!", "..\Icons\NoDevice.png")
	success:=0, errtxt:=" "
	If event="KeyDown"
	{
		try if !FileExist("..\Lib\reg\Atmos_" device_uuid ".reg") or !FileExist("..\Lib\reg\PCM_" device_uuid ".reg")
		{
			atext:=RegExReplace(FileRead("..\Lib\reg\Atmos_Base.reg"),"m)^;.*`r`n"), ptext:=RegExReplace(FileRead("..\Lib\reg\PCM_Base.reg"),"m)^;.*`r`n")
			afile:=FileOpen("..\Lib\reg\Atmos_" device_uuid ".reg", "w"), pfile:=FileOpen("..\Lib\reg\PCM_" device_uuid ".reg", "w")
			afile.Write(StrReplace(atext,"__UUID__",device_uuid, 1)), pfile.Write(StrReplace(ptext,"__UUID__",device_uuid, 1))
			afile.close(), pfile.close()
		}
		catch
			OnErrorOut(context, event, "Regfile error!", "..\Icons\NoDevice.png")
		; importing reg since manipulating registry with ahk gets a permission error
		if keyval="410000000100000000"
			run( A_Comspec " /c regedit /s " A_ScriptDir "\..\Lib\reg\Atmos_" device_uuid ".reg",,"Hide")
		else if keyval="410000000100000002" ; Dolby Atmos
			run( A_Comspec " /c regedit /s " A_ScriptDir "\..\Lib\reg\PCM_" device_uuid ".reg",,"Hide")
		else
			OnErrorOut(context, event, "Keyval error!", "..\Icons\NoDevice.png")
		; Fixes keyup event - hopefully
		Sleep 250
		if (keyval:=SubStr(RegRead(path device_uuid "\Properties", "{fd8a7b27-0b18-4025-ab1c-bdd6b32e1604},2"), 1, 18))=keyvalinit
			OnErrorOut(context, event, "Exec error!", "..\Icons\NoDevice.png") 
		success++
	}
	if keyval="410000000100000000"
		CreateJSON_Answer(context, " ", "..\Icons\PCM51.png", success)
	else if keyval="410000000100000002"
		CreateJSON_Answer(context, " ", "..\Icons\DAtmos.png", success)
}


GetDevUUID()
{
	device_name:="DENON-AVR", driver_name:="NVIDIA High Definition Audio"
	devicename_uuid:="{a45c254e-df1c-4efd-8020-67d146a850e0},2", driver_uuid:="{b3f8fa53-0004-438e-9003-51a46e139bfc},6"
	Loop reg, path,"KV"
		if RegRead(path A_LoopRegName, "DeviceState")=1
			and (curdev:=RegRead(path A_LoopRegName "\Properties", devicename_uuid))=device_name
			and (curdriver:=RegRead(path A_LoopRegName "\Properties", driver_uuid))=driver_name
			Return A_LoopRegName
}