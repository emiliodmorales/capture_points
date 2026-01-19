--[[--------------------------------------------------------------                                                                             
                                                                     dddddddd
TTTTTTTTTTTTTTTTTTTTTTT                                              d::::::d
T:::::::::::::::::::::T                                              d::::::d
T:::::TT:::::::TT:::::T                                              d:::::d 
TTTTTT  T:::::T  TTTTTT   ooooooooooo      ooooooooooo       ddddddddd:::::d 
        T:::::T        o:::::::::::::::oo:::::::::::::::o d::::::::::::::::d 
        T:::::T        o:::::ooooo:::::oo:::::ooooo:::::od:::::::ddddd:::::d 
        T:::::T        o::::o     o::::oo::::o     o::::od:::::d     d:::::d 
      TT:::::::TT      o:::::ooooo:::::oo:::::ooooo:::::od::::::ddddd::::::dd
      T:::::::::T       oo:::::::::::oo  oo:::::::::::oo   d:::::::::ddd::::d
      TTTTTTTTTTT         ooooooooooo      ooooooooooo      ddddddddd   ddddd

Version: 1.0
Contact: Discord - The Toodster#0001 || Steam - https://steamcommunity.com/id/freelancertood/

Disclaimer: If you mess with anything inside this file and you break it then it's on you. Do not come to me for support. 
If you don't know what you are doing then don't touch it.

As of 08/27/2022 this entire faction system has more than 2000 lines of code.

--]]------------------------------------------------------------

T_FACTIONS = T_FACTIONS || {}
T_FACTIONS.RaidConfig = T_FACTIONS.RaidConfig || {}
T_FACTIONS.ConquestConfig = T_FACTIONS.ConquestConfig || {}
T_FACTIONS.Faction_Raiders = T_FACTIONS.Faction_Raiders || {}
T_FACTIONS.Conquest_Defenders = T_FACTIONS.Conquest_Defenders || {}

FileTbl = {}

-- Fonts
if CLIENT then
	surface.CreateFont( "AFontV1", {
		font = "Trebuchet24",
		extended = false,
		size = 40,
		weight = 800,
	} )

	surface.CreateFont( "BFontV1", {
		font = "Trebuchet24",
		extended = false,
		size = 25,
		weight = 1000,
	} )

	surface.CreateFont( "CFontV1", {
		font = "Trebuchet24",
		extended = false,
		size = 35,
		weight = 550,
	} )

	surface.CreateFont( "DFontV1", {
		font = "Trebuchet24",
		extended = false,
		size = 20,
		weight = 550,
	} )
end

local Folders = {
	"t_conquest",
	"t_raid",
	"t_crystals",
	"t_solo",
	"t_afk",
}

for _, folder in ipairs( Folders ) do 
	for _, files in ipairs( file.Find( "t_content/" .. folder .. "/*.lua", "LUA" ) ) do 
		if string.lower( string.Left( files, 3 ) ) == "sv_" then
			if SERVER then
				include( "t_content/" .. folder .. "/" .. files )
				table.insert( FileTbl, files )
			end
		elseif string.lower( string.Left( files, 3 ) ) == "cl_" then
			AddCSLuaFile( "t_content/" .. folder .. "/" .. files )
			include( "t_content/" .. folder .. "/" .. files )
			table.insert( FileTbl, files )
		end
	end
end

for _, file in ipairs( file.Find( "t_configs/*.lua", "LUA" ) ) do
	if SERVER then
		AddCSLuaFile( "t_configs/" .. file )
		include( "t_configs/" .. file )
		table.insert( FileTbl, file )
	elseif CLIENT then
		include( "t_configs/" .. file )
		table.insert( FileTbl, file )
	end
end

hook.Add( "PostGamemodeLoaded", "T.LoadTheFiles", function() 
	for _, final in ipairs( FileTbl ) do
		MsgC( Color( 167, 66, 245 ), "[T-FACTIONS] ", Color( 255, 255, 255 ), "'" .. final .. "' successfully loaded!" )
		print( "\n" )
		PrintSuccess = true
	end
end )

if PrintSuccess then
	table.Empty( FileTbl )
	FileTbl = {} -- Do I need this? Probably not, oh well.
	PrintSuccess = false
end

hook.Add( "ShutDown", "T.EmptyTables", function() 
	T_FACTIONS = {}
	T_FACTIONS.Config = {}
	T_FACTIONS.Faction_Raiders = {}
	T_FACTIONS.Conquest_Defenders = {}
	FileTbl = {}
	MsgC( Color( 167, 66, 245 ), "\n[T-FACTIONS] ", Color( 255, 255, 255 ), "Saving data and emptying faction tables.\n" )
end )