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

--]]------------------------------------------------------------

T_FACTIONS = T_FACTIONS || {}
T_FACTIONS.AFKConfig = T_FACTIONS.AFKConfig || {}

hook.Add("PlayerInitialSpawn", "AAFK_PlayerInitialSpawn", function( ply )
	ply.TInactive = false
	ply.TLastActive = CurTime()
	ply.TCheck = true
end )

hook.Add( "PlayerSay", "AAFK_HandleTextChat", function( ply, text, teamOnly )
	ply.TLastActive = CurTime()
	if ply.TInactive then AAFK_SetPlayerAFK( ply, false ) end
	if string.lower( text ) == "/afk" then
		for k, v in pairs( player.GetAll() ) do 
			v.TLastActive = CurTime()
			AAFK_SetPlayerAFK( v, false )
			v.TInactive = false
		end
	end
end )

hook.Add( "KeyPress", "AAFK_HandleMovement", function( ply, key )
	ply.TLastActive = CurTime()
	if ply.TInactive then AAFK_SetPlayerAFK( ply, false ) end
end )

function AAFK_SetPlayerAFK( ply, afk )
	ply.TInactive = afk
	ply:SetNWBool("TInactive", afk )

	if afk then
		if table.HasValue( T_FACTIONS.Faction_Raiders, ply:SteamID() ) then
			table.RemoveByValue( T_FACTIONS.Faction_Raiders, ply:SteamID() )
			SetGlobalInt( "T_FACTIONS.ActiveRaiders", table.Count( T_FACTIONS.Faction_Raiders ) )
			ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "You have been removed from the raid for being AFK." )
			if GetGlobalInt( "T_FACTIONS.ActiveRaiders" ) <= 0 || table.IsEmpty( T_FACTIONS.Faction_Raiders ) then
				net.Start( "T_FACTIONS.FactRaidEnd" )
				net.Broadcast()
				timer.Remove( "RaidCountdown" )
				SetGlobalInt( "T_FACTIONS.ActiveRaiders", 0 )
				MsgAll( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "The raid on The " .. GetGlobalString( "T_FACTIONS.Defenders" ) .. " is over. The " .. GetGlobalString( "T_FACTIONS.Defenders" ) .. " win!" )
				print( "Table count is now " .. table.Count( T_FACTIONS.Faction_Raiders ) )
			end
		elseif table.HasValue( T_FACTIONS.Conquest_Defenders, ply:SteamID() ) then
			table.RemoveByValue( T_FACTIONS.Conquest_Defenders, ply:SteamID() )
			ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "You have been removed from the conquest for being AFK." )
			SetGlobalInt( "T_FACTIONS.ConquestPlayers", table.Count( T_FACTIONS.Conquest_Defenders ) )
			if GetGlobalInt( "T_FACTIONS.ConquestPlayers" ) <= 0 || table.IsEmpty( T_FACTIONS.Conquest_Defenders ) then
				net.Start( "T_FACTIONS.FactConqEnd" )
				net.Broadcast()
				timer.Remove( "ConqCountdown" )
				SetGlobalInt( "T_FACTIONS.ConquestPlayers", 0 )
				SetGlobalBool( "T_FACTIONS.ConquestActive", false )
				MsgAll( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "Conquest at " .. GetGlobalString( "T_FACTIONS.ConquestLocation" ) .. " over. The " .. GetGlobalString( "T_FACTIONS.ConquestHost" ) .. " lost!" )
			end
		else
			ply:ChatPrint( "You are now AFK." )
		end
	else
		ply:ChatPrint("You have returned from being AFK.")
	end
end

function AAFK_CheckAFKPlayer()
	for k, v in pairs( player.GetAll() ) do
		if v.TCheck and not v.TInactive and ( CurTime() - v.TLastActive ) > T_FACTIONS.AFKConfig.TimeToAFK * 60 then
			AAFK_SetPlayerAFK( v, true )
		end
	end
end

SGN_Think = 1
SGN_NextThink = CurTime() + SGN_Think
hook.Add("Think", "AAFK_Think", function()
	if CurTime() <= SGN_NextThink then return end
	SGN_NextThink = CurTime() + SGN_Think
	AAFK_CheckAFKPlayer()
end )