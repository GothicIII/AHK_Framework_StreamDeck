#include stdtovarlib.ahk

class nvsmi_pwrstat
{	
	Get()
	{
		RegExMatch(stdouttovar("nvidia-smi -q -d POWER").Output,"Current Power Limit.*([0-9]{3})",&output)
		Return substr(output[0],-3)//10
	}
	Set(cpl)
	{
		if !A_IsAdmin
		{
			Msgbox("Admin permissions required to set Powerlimit. Sorry.`nRestart AHK Framework with elevated rights to use this feature!","Error: Chaning Nvidia GPU Powerlimit", 0x30 " T2")
			Return -1
		}
		Runwait(A_ComSpec ' /c' "nvidia-smi -pl " cpl*10,,"hide")
		; waiting for the driver to catch up
		while cpl!=this.Get()
			Sleep 100
	}
	Tgl()
	{
		cpl:=this.Get()
		if Between(15,24,cpl)
			cpl:=25
		else if Between(25,34,cpl)
			cpl:=35
		else if Between(35,44,cpl)
			cpl:=45
		else
			cpl:=15
		this.Set(cpl)
		Return cpl
	}
}

Between(a,b,var)
{
	if var>=a and var<=b
		Return 1
	Return 0
}