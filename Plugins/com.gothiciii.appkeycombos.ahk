;###{
;###"Icon": "Icons/FN", 
;###"Name": "AppKeyCombos", 
;###"States": [
;###{
;###"Image": "Icons/FN"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "Keycombinations override", 
;###"UUID": "com.gothiciii.AppKeyCombos"
;###}
#NoTrayIcon
#UseHook

com_gothiciii_appkeycombos(*){
}

;VK5D & a::WinMove(0,0,,,"A")
>!w::WinMove(0,0,,,"A")

;Layout modifications
#HotIf not WinActive("ahk_exe DJMax Respect V.exe")
{
>!a::ä
+>!a::Ä
>!o::ö
+>!o::Ö
>!u::ü
+>!u::Ü
>!e::€
>!s::ß
<+Del::Home
<+Ins::End
}