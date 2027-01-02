# AHK_Framework_StreamDeck
Continuation of this project https://github.com/GothicIII/AHK_StreamDeck_lib

This AHK framework is completely written in AHK and communicates with the StreamDeck API to draw tiles. It currently supports keypads, dials and pretty much all API event calls from StreamDeck SDK.
It has a plugin based system so plugins in the plugin-folder can be added/removed at runtime.

### How it works
<img width="1273" height="720" alt="API" src="https://github.com/user-attachments/assets/e8ae5586-2d08-4481-89ef-32f6c098373d" />


The StreamDeck process calls AHK_Framework (AHK_AdminLauncher only forwards parameters) which creates a websocket listener to
send receive json events.
The AHK Framework forwards those events to the Event Processor (Event Reaction) which hold variables in memory and forwards 
exec signals with parameters (based on event/plugin) back to the AHK Framework.
Finally AHK Framework executes each plugin and those plugins can directly callback the Streamdeck API by using the websocket listener from AHK Framework to update their tiles/dials.
AHK_Framework also tracks the pid from each plugin to kill them when neccessary.

To communicate between the AHK Framework, plugins and EventProcessor the Windows message events are used (mainly WM_Copydata). They trigger on snd/rcv events so pseudo-
multitasking is achieved (remains at 1 thread per module but may spawn async subprocesses).

The Event Processor (ER) gets all events and decides which variables to store/process and passthroughs those as exec signal params to AHK Framework (which executes them).

Plugins control what happens with their corresponding tile and update it. They usually don't run permanently. They receive the context (to callback), the event and optional extra parameter.
Each plugin has an uuid which is written in the manifest.json. That uuid SHOULD exist as .ahk in the plugins-folder. Exceptions are done in AHK Framework (func ExecPlugins()).
The header of the plugins files contain the json data from which manifest.json is build.

A simple plugin e.g. to display a String and a png can be done with 2 lines of code without editing AHK Framework or ER.

Please look into plugins/com.gothiciii.debug.ahk for examples.

### Installation
1. clone this repo
2. [Go to AHKv2 website](https://www.autohotkey.com/v2/) and get yourself a "AutoHotkey64.exe". Put it into the repo directory
4. Download [ahk2exe](https://github.com/AutoHotkey/Ahk2Exe)
   
   a) For Admin rights (strongly recommended) compile AHK_AdminLauncher.ahk
   
   or
   
   b) compile AHK_Framework.ahk and edit in manifest.json the "CodePath" attribute to match the .exe
5. <Optional> Remove not needed plugins its folder. (Some plugins won't work without admin permissions, so remove those to stop errors) 
   Then use buildmanifest.ahk (drag onto AutoHotkey64.exe) to rebuild the manifest.json. Recheck the "CodePath" attribute
6. a) Navigate to %AppData%\Elgato\StreamDeck\Plugins\ and create a folder com.gothiciii.ahk.plugin.compilation.sdPlugin. Copy everything from the repo to this directory.
   
   or
   
   b) Create a zip file from the repo directory and call it com.gothiciii.ahk.plugin.compilation.streamdeck. Double click it to install.
7. Run StreamDeck and a new category "AHK Plugins" should be in the list.
8. Use them as usual

### Create your own plugin
1. Create the .ahk in Plugins. Recommended: Use com.gothiciii.debug.ahk as foundation.
   Plugins get multiple parameter from AHK Framework (up to 5).
   
   1st: hwnd of the websocket window (which is AHK_Framework). Needed for callback.
   
   2nd: context this is a uuid from streamdeck of the tile to target
   
   3rd: event from StreamDeck
   
   4th: function to call (usually the name of the plugin; override in AHK_Framework.ExecPlugin())
   
   5th: optional extra parameter
   
   Usually plugins do something based on an event. They exit after processing it.
   While loops need edits in AHK_Framework/EventReaction!
   Any permanent needed variables need rules in EventReaction!
3. Edit the header according to your needs. They are read by BuildManifest.ahk later.
4. For dials put your layout.json in Layouts.
5. For pictures use Icons.
6. Rebuild manifest.json by dragging BuildManifest.ahk onto AutoHotkey64.exe. Tiles affected must be deleted and recreated to show the changes!
7. Restart StreamDeck.

### Shipped plugins
Look [Here](https://github.com/GothicIII/AHK_Framework_StreamDeck/blob/main/Plugins/README.MD)

### ToDo
-Implement custom event: longkeypress

-Create more icons

-Maybe look into communication between seperate privilage level to split plugins with Admin_rights and without.

-Implement property inspector to interact with StreamDeck Gui
