;###{
;###"Icon": "Icons/WindowsXP", 
;###"Name": "Toggle VM", 
;###"States": [
;###{
;###"Image": "Icons/WindowsXP",
;###"TitleAlignment": "bottom", 
;###"FontSize": "6"
;###}
;###],
;###"UserTitleEnabled": false,	  
;###"SupportedInMultiActions": false,
;###"Tooltip": "runs or shutdowns Windows XP VM", 
;###"UUID": "com.gothiciii.vmtoggle.action"
;###}
#NoTrayIcon
#include ..\lib\json.ahk
if A_Args.Length<4
	ExitApp
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_vmtoggle_action(context,event:="",*)
{
	VMButtonResults(15,context)
	VMButtonResults(state:=ConnectToServer("status"))
	if state=11
		{
			TestRDP()
		}
	if event="keyDown"
		ToggleVMState(ConnectToServer("status"))
}

ConnectToServer(arg)
{
	static pid:=""
	if !pid 
	{
		run("wsl echo ok",,"hide",&pid)
		while(ProcessExist(pid)) 
		{
			sleep 500
			if A_Index=20
				Return 254
		}
	}
	if (exitcode:=Runwait("wsl ssh -i /home/tom/windowsxp windowsxp@debian-server2.Heim.com " arg,,"hide"))=255
		{
		sleep 5000
		; Try again
		Return Runwait("wsl ssh -i /home/tom/windowsxp windowsxp@debian-server2.Heim.com " arg,,"hide")
		}
	else 
		Return exitcode
}

; Takes a long time for the system to be ready (~1 min after startup). I'd guess this is the fault of the network macvtap mode. Or it is a delay of winlogon.exe which boots the service later to reduce boot time.
TestRDP()
{
	while(A_Index<91 and !(laststate:=Runwait("powershell -Command $tcpClient = New-Object System.Net.Sockets.TcpClient; exit ($tcpClient.ConnectAsync('vWindowsXP', '3389').Wait(1))",,"hide")))
	{	
		VMButtonResults(114)
		sleep 1000
		if A_Index=90
			laststate:=2
	}
	VMButtonResults(15+laststate)
}
	
ToggleVMState(status)
{
	arg:=""
	if status=10
		arg:="start"
	else if status=11
		arg:="shutdown"
	VMButtonResults(status+2)
	if VMButtonResults(ConnectToServer(arg)) 
		Return
	while (A_Index<61 and (laststate:=ConnectToServer("status"))=status)
	{
		VMButtonResults(14)
		if A_Index=60
			laststate:=253
	}
	VMButtonResults(laststate)
	if laststate=11
		TestRDP()
}

VMButtonResults(code,context:="")
{
	static persistentcontext:=context
	static buttontitle:="", counter:=62
	xpicon:=""
	state:=0
	switch(code)
	{	
		case  0:
			Return 0
		case 10:
			xpicon:="..\Icons\WindowsXP_Offline.png"
			buttontitle:="Start WinXP"
		case 11:
			xpicon:="..\Icons\WindowsXP.png"
			buttontitle:="Checking Net!"
		case 12:
			buttontitle:="Starting VM!"
			state:=1
		case 13:
			buttontitle:="Stopping VM!"
			state:=1
		case 14:
			buttontitle:=buttontitle "."
		case 15:
			xpicon:="..\Icons\WindowsXP_Offline.png"
			buttontitle:="Checking Env!"
		case 16:
			buttontitle:="Shutdown"
			counter:=62
		case 17:
			xpicon:="..\Icons\Error.png"
			buttontitle:="RDP timeout!"
		case 114:
			buttontitle:="ready in ~" counter-- "s"
		case 254:
			xpicon:="..\Icons\Error.png"
			buttontitle:="WSL not ready!"
		case 255:
			xpicon:="..\Icons\Error.png"
			buttontitle:="HV not ready!"
		Default:
			xpicon:="..\Icons\Error.png"
			buttontitle:=substr(buttontitle,-5) " Error:" code
			state:=2
	}
	CreateJSON_Answer(persistentcontext,buttontitle,xpicon,state)
}
