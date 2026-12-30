AskForSettings(context)
{
	SendData('{"event":"getSettings","context":"' . context . '"}')
}

; Some API events do not support real numbers like setTitle(). Use '_str_' as prefix to force conversion to str
ConstructJson(context, event, mapdata:="")
{
	SendData('{"context":"' context '","event":"' event '"' (mapdata?',"payload":{' hMaptoJSONStr(mapdata) '}}':'}'))
}

;status: 0 - system, 1 - ok, 2 - error
;not really needed anymore
CreateJSON_Answer(context,buttontitle,pngicon,status:=0)
{
	ConstructJson(context, "setTitle", Map("title",buttontitle,"target",0))
	if FileExist(pngicon)
		ConstructJson(context, "setImage", Map("image","data:image/png;base64," . FileTob64(pngicon),"target",0))
	if status=1
		ConstructJson(context, "showOk")
	if status=2
		ConstructJson(context, "showAlert")
}

; Converts a binary file to an base64-encoded String.s
FileTob64(File)
{
	str:=FileRead(File, "RAW")
	size:=0
    if !(DllCall("crypt32\CryptBinaryToString", "ptr", str, "uint", str.size, "uint", 0x40000001, "ptr", 0, "uint*", &size))
        throw Error("conversion failed", -1)
    buf := Buffer(size << 1, 0)
    if !(DllCall("crypt32\CryptBinaryToString", "ptr", str, "uint", str.size, "uint", 0x40000001, "ptr", buf, "uint*", &size))
        throw Error("conversion failed", -1)
    return StrGet(buf)
}

;str := "Bunny Bunny CarroA CarroB CarroC CarroD"
;str := "Tekken Tag Tournament Piano Intro -Massive True Mix-"
;str := "sO mUCH iN LUV ~Melodic Twisted Mix~"
;We have 12 chars room at char size 6, keep in mind some are wide like 'L'
;Recheck replace variable, there is surely a case which is not tested
FormatStrForSDTile(str,len:=10)
{
	position:=1, breaklist:=[0], lastblank:=0, lastsymbol:=0
	loop parse str
	{
		if A_Loopfield=" "
			lastblank:=A_Index
		else if A_Loopfield~="[^a-zA-Z0-9 ]"
			lastsymbol:=A_Index
		if Mod(position-breaklist[breaklist.length],len+1)=0
		{
			if lastblank>position-len and lastblank>0
				breaklist.push(lastblank)
			else if lastsymbol>position-len and lastsymbol>0
				breaklist.push(lastsymbol)
			else
				breaklist.push(position)
			data_two .= SubStr(str,breaklist[breaklist.length-1]+1,breaklist[breaklist.length]-breaklist[breaklist.length-1]-(breaklist[breaklist.length]=lastblank?1:0)) "\n"
		}
		position++
	}
	Return data_two .= SubStr(str,breaklist[breaklist.length]+1)
}

; recursive helper function to create a Map object from a JSON-String
; Needs clean json, no spaces between vars Version 2 with proper recursive Maps
hCreateMapNew(StrArr, depth:=0)
{
	mapobj:=Map()
	static abspos:=1
	while(StrArr.length>1)
	{
		if SubStr(StrArr[2],1,1)="{"
		{
			StrArr[2]:=LTrim(StrArr[2])
			mapobj.Set(LTrim(StrArr.RemoveAt(1),"{"), hCreateMapNew(StrArr, depth+1))
			if StrArr.Length=0
				break
			StrArr.RemoveAt(1,StrArr.Length-abspos)
		}
		else if SubStr(StrArr[2],1,1)="["
		{
			arr:=""
			while StrArr.length>1 and !InStr(StrArr[2],"]")
			{
				arr.=StrArr.RemoveAt(2) ","
			}
			arr.=strreplace(StrArr.RemoveAt(2),"}")
			mapobj.Set(StrArr.RemoveAt(1), arr)
		}
		else if SubStr(StrArr[2],-1,1)="}"
		{
			mapobj.Set(LTrim(StrArr[1],"{"), StrArr[2]:=RTrim(StrArr[2],"}"))
			StrArr.RemoveAt(1,2)
			break
		}
		else
		{
			mapobj.Set(LTrim(StrArr[1],"{"), StrArr[2]:=RTrim(StrArr[2],"}"))
			StrArr.RemoveAt(1,2)
		}
	}
	abspos:=StrArr.Length
	Return mapobj
}

GetSettingsFromEventData(eventd)
{
	Return (result:=JsonToMap(eventd)["payload"]["settings"])=""?Map():result
}

; Recursive helper Function to convert a Map object back to a JSON-String 
hMaptoJSONStr(mapobj)
{
	for nam,val in mapobj
		if type(val)="Map"
			stringchain .= chr(34) nam chr(34) ":{" hMapToJSONStr(val) "},"
		else
		{
			;simple test for numerical vars
			try val := val+0
			catch
				if val!="false" and val!="true"
					val := chr(34) val chr(34)
			stringchain .=  chr(34) nam chr(34) ":" (substr(val,2,5)="_str_"? chr(34) substr(val,7) : val) ","
		}
	Return substr(stringchain,1,-1)
}

; Creates a Map object from a json String, so objects can be set/get.
; Should fail on String attributes containing ":" or "{" or "}"
JSONToMap(jsonstring)
{
	;new needs huge rework
	jsonstring := strreplace(jsonstring,chr(34))
	jsonstring := strreplace(jsonstring,"{}")
	jsonstring := strreplace(jsonstring,":,",':empty,')
	;Msgbox jsonstring
	Return hCreateMapNew(strsplit(substr(jsonstring,2,-1),[",",":"],""))
}

MapToJSONStr(jsonmap)
{
	Return "{" strreplace(hMapToJSONStr(jsonmap),chr(34) chr(34),chr(123) chr(125)) "}"
}

OnErrorOut(context, event, textstr, icon:="")
{
	if not event="WillDisappear"
	{
		CreateJSON_Answer(context, FormatStrForSDTile(textstr), "", 2)
		Sleep 15000
		CreateJSON_Answer(context, " ", icon)
	}
	Exit 1
}

; Has to wait for confirmation, postmessage only supports integer
; param=1 is coming from EventReaction
SendData(str, targethwnd:=A_Args[1], param:=0)
{  
    SizeInBytes := (StrLen(str)+1)*2
	CopyDataStruct := Buffer(3*A_PtrSize)
    NumPut( "Ptr", SizeInBytes, "Ptr", StrPtr(str), CopyDataStruct, A_PtrSize)
	try Sendmessage(0x004A,param,CopyDataStruct,,"ahk_id" targethwnd)
}

SetFeedback(context, mapdata)
{
	ConstructJson(context, "setFeedback", mapdata)
}

SetFeedbackLayout(context, mapdata)
{
	ConstructJson(context, "setFeedbackLayout", mapdata)
}

SaveSettings(context, mapdata)
{
	ConstructJson(context, "setSettings", mapdata)
}

; used for debugging
dbghCreateMapNew(StrArr, depth:=0)
{
	rem:=0, endstr:="", mapobj:=Map()
	static abspos:=1, dbgstr:="", origstr:=""
	;Msgbox(Depth ":" StrArr.length " " StrArr[1])
	for i in StrArr
		origstr.=i
	while(StrArr.length>1)
	{
		try { 
		if SubStr(StrArr[1],1,1)="{" or SubStr(StrArr[1],-1,1)="}"
		{
			StrArr[1]:=StrReplace(StrArr[1],"{")
			StrArr[1]:=StrReplace(StrArr[1],"}")
		}
		
		if SubStr(StrArr[2],1,1)="{"
		{
			;mapobj.Set("fuckyou", "hELLO")
			dbgstr .="Making map and removing " (dbgcache:=StrArr[1]) "<<<`n"
			mapobj.Set(Depth ":" StrArr.RemoveAt(1), dbghCreateMapNew(StrArr, depth+1))
			;dbgstr .= "Checking map " dbgcache "`n---`n"
			
			;for i in mapobj[Depth ":" dbgcache]
			;	dbgstr .= "Check " i ":" Type(i) "`n"
			;dbgstr .= "---`n"
			if StrArr.Length=0
				break
			StrArr.RemoveAt(1,StrArr.Length-abspos)
		}
		else if SubStr(StrArr[2],1,1)="["
		{
			;Msgbox StrArr[2]
			dbgstr .= StrArr[1] "is an arr, items left: " StrArr.length "`n"
			arr:=""
			while StrArr.length>1 and !InStr(StrArr[2],"]")
			{
				arr.=StrArr.RemoveAt(2) ","
			}
			arr.=strreplace(StrArr.RemoveAt(2),"}")
			mapobj.Set(StrArr[1], arr)
			;Msgbox("Final ARR: " arr "items left: " StrArr.length "`n")
		}
		else if SubStr(StrArr[2],-1,1)="}"
		{
			mapobj.Set(Depth ":" StrArr[1], StrArr[2]:=RTrim(StrArr[2],"}"))
			dbgstr .=Depth ":" StrArr[1] ":" StrArr[2] "`nEnding map>>>" "`n"
			StrArr.RemoveAt(1,2)
			break
		}
		else
		{
			dbgstr .= Depth ":" StrArr[1] ":" StrArr[2] "`n"
			mapobj.Set(Depth ":" StrArr[1], StrArr[2])	
			StrArr.RemoveAt(1,2)
		}
		}
		catch
		{
			Msgbox("DEBUG:`n`n`n" dbgstr "`n StrArr: " StrArr[1] "`n" origstr)
			break
		}
	}
abspos:=StrArr.Length
;if depth=2
;	for i in mapobj
;		Msgbox i
;if depth=0
	;Msgbox dbgstr, dbstr:=""
Return mapobj
}