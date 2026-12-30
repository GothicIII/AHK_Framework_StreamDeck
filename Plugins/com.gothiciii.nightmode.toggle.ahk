;###{
;###"Icon": "Icons/DayNight",
;###"Name": "Toggle Night/Day mode",
;###"States": [
;###{
;###"Image": "Icons/DayNight",
;###"TitleAlignment": "bottom", 
;###"FontSize": "6"
;###}
;###],
;###"UserTitleEnabled": false,	  
;###"SupportedInMultiActions": false,
;###"Tooltip": "Toggle between Night and Day mode. - Not working", 
;###"UUID": "com.gothiciii.nightmode.toggle"	
;###}
#NoTrayIcon
#include ..\lib\json.ahk
if A_Args.Length<4
	ExitApp
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

;Remarks:
;Bytes 30-35 (32-37) have an unknown data format. They change very infrequently.
;When Bytes 11-15 are full (0xff), toggle won't work anymore. That's why regdelete comes into play.
;It really only works for this specific PC. Short inspections showed that most bytechains are much shorter and only change 1 byte for en-/disabling.
;That byte changes to a value which is still not reverse engineered.
com_gothiciii_nightmode_toggle(context,event, *)
{
	regpath:="HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CloudStore\Store\DefaultAccount\Current\default$windows.data.bluelightreduction.bluelightreductionstate\windows.data.bluelightreduction.bluelightreductionstate"
	regvalue:=RegRead(regpath,"data")
	NewReg:=[]
	Loop Parse regvalue
	{
		if Mod(A_Index,2)>0
			curchar:=("0x" A_Loopfield) * 0x10
		else
		{
			Newreg.push(curchar + ("0x" A_Loopfield))
			curchar:=""
		}
	}
	if event="KeyUp"
	{
		;enable Day mode
		if format("{:02x}",Newreg[20])="15"
		{
			NewReg.RemoveAt(25,2)
			NewReg[20]:=0x13
		}
		;enable Night mode
		else if format("{:02x}",Newreg[20])="13" or format("{:02x}",Newreg[20])="10" or format("{:02x}",Newreg[20])="12"
		{
			NewReg.InsertAt(25,0x10)
			NewReg.InsertAt(26,0x00)
			NewReg[20]:=0x15
		; The next day? New condition: 0x20:10, 0x20:12
			if format("{:02x}",Newreg[25])="c6"
			{
				NewReg.InsertAt(27,0xd0)
				NewReg.InsertAt(28,0x0a)
				NewReg.InsertAt(29,0x02)
			}
		}
		else
		{
				Msgbox("Did nothing, did not recognize pattern:`n" regvalue)
				Return
		}
		loop 5
			if format("{:02x}",Newreg[A_Index+10])!="FF"
			{
				format("{:02x}",NewReg[A_Index+10]++)
				break
			}
			else if A_Index=5
				deletekey:=1
		NewData:=""
		for val in NewReg
			NewData:=NewData format("{:02x}",val)
		if !(IsSet(deletekey))
			RegWrite(NewData,"REG_BINARY",regpath,"Data")
		else
			RegDelete(regpath,"Data")
	}
	if format("{:02x}",Newreg[20])=0x0F
	{
		mode:="Night Mode"
		png:="..\Icons\NightMode.png"
	}
	else if format("{:02x}",Newreg[20])=13
	{
		mode:="Day Mode"
		png:="..\Icons\DayMode.png"
	}
	else
	{
		CreateJSON_Answer(context,"Error","..\Icons\Error")
		Return
	}
	CreateJSON_Answer(context,mode,png)
}