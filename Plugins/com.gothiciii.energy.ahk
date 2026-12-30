;###{
;###"Icon": "", 
;###"Name": "Energy Plan", 
;###"States": [
;###{
;###"TitleAlignment": "middle", 
;###"FontSize": "6"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "Toggles energy profiles", 
;###"UUID": "com.gothiciii.energy"
;###}
#NoTrayIcon
#include ..\lib\json.ahk
#include ..\lib\stdtovarlib.ahk

if A_Args.Length<4
	ExitApp
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

class energy_chg
{
	Get(energy_scheme)
	{
		if energy_scheme="current"
			RegExMatch(stdouttovar("powercfg /GETACTIVESCHEME").Output,"([0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}).*\((.*)\)",&output)
		else
			RegExMatch(stdouttovar("powercfg /L").Output,"([0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}).*\((" energy_scheme ")\)",&output)
		Return output
	}
	Set(energy_scheme)
	{
		; Test, maybe it needs some more love
		Runwait(A_ComSpec ' /c' "powercfg /S " This.Get(energy_scheme)[1],,"hide")
		Return 0
	}
	Tgl()
	{
		if this.Get("current")[3]="Ausbalanciert"
			this.Set("H”chstleistung")
		else
			this.Set("Ausbalanciert")
	}
}

com_gothiciii_energy(context, event, *)
{
	state:=energy_chg()
	if event="KeyDown"
		state.tgl()
	butstr:=state.Get("current")[3]
	CreateJSON_Answer(context,FormatStrForSDTile((butstr="H”chstleistung"?"Höchstleistung":butstr),14),"")
}