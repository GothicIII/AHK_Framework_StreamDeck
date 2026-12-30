CheckManifest()

CreateManifest(flist, mlist)
{
	fpos:=0, bracketcnt:=0
	RegExReplace(flist,"i)com.gothiciii.[a-z_]+",,&flistcnt)
	RegExReplace(mlist,"i)com.gothiciii.[a-z_]+",,&mlistcnt)
	newmanifest:='{`n  "Actions": [`n'
	loop Files ".\Plugins\com.gothiciii.*.ahk"
	{
		while fpos:=RegExMatch(FileRead(A_LoopFileFullPath), 'mi)^;###(.*)', &position, ++fpos)
		{
			RegExReplace(position[1],"[\{]",,&openbracket)
			bracketcnt+=openbracket
			newmanifest.= SpaceHelper(bracketcnt) position[1] "`n"
			RegExReplace(position[1],"[\}]",,&closebracket)
			bracketcnt-=closebracket
		}
		newmanifest:=SubStr(newmanifest,1,InStr(newmanifest,"}",,-1)) ",`n"
	}
	newmanifest:=SubStr(newmanifest,1,InStr(newmanifest,",",,-1)-1) '`n  ],`n  "SDKVersion": 2,`n  "Author": "GothicIII",`n  "CodePath": "AHK_AdminLauncher.exe",`n  "Description": "Useful Actions based on AHK",`n  "Name": "AHK Plugin Framework",`n  "Icon": "DualMonitor",`n  "URL": "https://github.com/GothicIII/AHK_StreamDeck_lib",`n  "Version": "4",`n  "Category": "AHK Plugins",`n  "CategoryIcon": "Icons/AHK",`n  "OS": [`n  {`n    "Platform": "windows",`n    "MinimumVersion" : "10"`n  }`n  ],`n  "Software":`n  {`n    "MinimumVersion" : "4.1"`n  }`n}'
	try FileDelete("manifest.json")
	FileAppend(newmanifest,"manifest.json")
	if flistcnt<mlistcnt
		Msgbox("Some tiles were removed due to missing code snippets!", "Manifest.json updated!", 0x40)
	else if mlistcnt<flistcnt
		Msgbox("New tiles added to Streamdeck!", "Manifest.json updated!", 0x40)
}

CheckManifest()
{
	uuidarr:=[], fpos:=0, uuidstr:="", funclist:=""
	loop Files ".\Plugins\com.gothiciii.*.ahk"
	{
		 curfile:=FileRead(A_LoopFileFullPath)
		 while fpos:=RegExMatch(curfile, 'mi)^(com.gothiciii.[a-z.]+)', &position, ++fpos)
			funclist.=position[1] "`n"
	}
	funclist:=Sort(funclist)
	
	; read UUID of manifest.json
	if FileExist("manifest.json")
		while fpos:=RegExMatch(FileRead(".\manifest.json"), 'mi)^\s+"UUID": "([a-z.]+)"', &position, ++fpos)
			uuidstr .= position[1] "`n"
	;uuidstr:=Sort(StrReplace(uuidstr,".","_"))
	;Msgbox(uuidstr "`n" funclist)
	if funclist!=uuidstr
		CreateManifest(funclist, uuidstr)
}

SpaceHelper(cnt)
{
	spacestr:=""
	Loop cnt
		spacestr.="  "
	Return spacestr
}