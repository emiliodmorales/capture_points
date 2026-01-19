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
T_FACTIONS.ConquestConfig = T_FACTIONS.ConquestConfig || {}

-- Timer Variable
local ConqTimer = T_FACTIONS.ConquestConfig.ConquestTimer

-- Debug Variable
local tries = 0

-- Cooldown Variable
local ConqCooldown = 0

local AFKCheckTbl = {}

--[[
----------------------------------------------------------
IMPORTANT GLOBALS - DO NOT REMOVE.
----------------------------------------------------------
Var Name | Type | Context
----------------------------------------------------------
T_FACTIONS.ConquestPlayers | Int | Number of defenders for the conquest.
T_FACTIONS.ConquestLocation | String | Name of the conquest capture point.
T_FACTIONS.ConquestHost | String | Name of the host faction.
T_FACTIONS.ConquestActive | Bool | Conquest active or not.
T_FACTIONS.ConquestTimer | Int | Conquest timer.
T_FACTIONS.ConquestWinner | String | Conquest winner.
----------------------------------------------------------
--]]

if SERVER then
	util.AddNetworkString( "T_FACTIONS.FactConqEnd" )
	util.AddNetworkString( "T_FACTIONS.ConqInvite" )
	util.AddNetworkString( "T_FACTIONS.Conquesters" )
	util.AddNetworkString( "T_FACTIONS.ConquestDefenders" )
	util.AddNetworkString( "T_FACTIONS.AddToConquest" )

	T_FACTIONS.ConqCooldown = function() 
		timer.Create( "ConqCooldown", 0, T_FACTIONS.ConquestConfig.ConquestCooldown, function() -- REMINDER TO SET TO MINUTES
			SetGlobalInt( "T_FACTIONS.ConqCooldown", GetGlobalInt( "T_FACTIONS.ConqCooldown" ) - 1 )
			if GetGlobalInt( "T_FACTIONS.ConqCooldown" ) <= 0 then
				timer.Stop( "ConqCooldown" )
				timer.Remove( "ConqCooldown" )
			end
		end )
	end

	T_FACTIONS.PhaseOneCountdown = function() 
		timer.Create( "ConqCountdown", 1, T_FACTIONS.ConquestConfig.PhaseOneTimer * 60, function() 
			SetGlobalInt( "T_FACTIONS.ConquestTimer", GetGlobalInt( "T_FACTIONS.ConquestTimer" ) - 1 )
		end )
		net.Start( "T_FACTIONS.Conquesters" )
		net.Broadcast()
	end

	T_FACTIONS.PhaseTwoCountdown = function() 
		timer.Create( "ConqCountdown", 1, T_FACTIONS.ConquestConfig.PhaseTwoTimer * 60, function() 
			SetGlobalInt( "T_FACTIONS.ConquestTimer", GetGlobalInt( "T_FACTIONS.ConquestTimer" ) - 1 )
		end )
		net.Start( "T_FACTIONS.Conquesters" )
		net.Broadcast()
	end

	T_FACTIONS.ConquestPhaseOne = function() 
		if GetGlobalBool( "T_FACTIONS.ConquestActive", true ) then
			timer.Create( "T_FACTIONS.PhaseOne", 2, 0, function() 
				if GetGlobalInt( "T_FACTIONS.ConquestTimer" ) > 0 then
					for _, turf in pairs( ents.FindByClass( "turf_point" ) ) do 
						if turf:GetTurfName() == GetGlobalString( "T_FACTIONS.ConquestLocation" ) then
							if ( GetGlobalString( "T_FACTIONS.ConquestHost" ) == "Sith Empire" && turf:GetTeam() == "Dark Side" ) || ( GetGlobalString( "T_FACTIONS.ConquestHost" ) == "Jedi Order" && turf:GetTeam() == "Light Side" ) || ( GetGlobalString( "T_FACTIONS.ConquestHost" ) == "Eternal Empire" && turf:GetTeam() == "Eternal Empire" ) then
								MsgAll( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "Phase 1 of the Conquest at " .. GetGlobalString( "T_FACTIONS.ConquestLocation" ) .. " over. Phase 2 started!" )
								SetGlobalString( "T_FACTIONS.ConquestPhase", "Phase Two" )
								T_FACTIONS.ConquestPhaseTwo()
								timer.Stop( "T_FACTIONS.PhaseOne" )
								SetGlobalInt( "T_FACTIONS.ConquestTimer", T_FACTIONS.ConquestConfig.PhaseTwoTimer * 60 )
								T_FACTIONS.PhaseTwoCountdown()
							end
						end
					end
				else
					for _, turf in pairs( ents.FindByClass( "turf_point" ) ) do 
						if turf:GetTurfName() == GetGlobalString( "T_FACTIONS.ConquestLocation" ) then
							if ( GetGlobalString( "T_FACTIONS.ConquestHost" ) == "Sith Empire" && turf:GetTeam() != "Dark Side" ) || ( GetGlobalString( "T_FACTIONS.ConquestHost" ) == "Jedi Order" && turf:GetTeam() != "Light Side" ) || ( GetGlobalString( "T_FACTIONS.ConquestHost" ) == "Eternal Empire" && turf:GetTeam() != "Eternal Empire" ) then
								MsgAll( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "Conquest at " .. GetGlobalString( "T_FACTIONS.ConquestLocation" ) .. " over. The " .. GetGlobalString( "T_FACTIONS.ConquestHost" ) .. " lost!" )
								SetGlobalBool( "T_FACTIONS.ConquestActive", false )
								timer.Stop( "T_FACTIONS.PhaseOne" )
								timer.Remove( "ConqCountdown" )
								net.Start( "T_FACTIONS.FactConqEnd" )
								net.Broadcast()
								T_FACTIONS.ConqCooldown()
							end
						end
					end
				end
			end )
		end
	end

	T_FACTIONS.ConquestPhaseTwo = function()
		if GetGlobalBool( "T_FACTIONS.ConquestActive", true ) then
			timer.Create( "T_FACTIONS.PhaseTwo", 2, 0, function() 
				if GetGlobalInt( "T_FACTIONS.ConquestTimer" ) > 0 then
					for _, turf in pairs( ents.FindByClass( "turf_point" ) ) do 
						if turf:GetTurfName() == GetGlobalString( "T_FACTIONS.ConquestLocation" ) then
							if ( GetGlobalString( "T_FACTIONS.ConquestHost" ) == "Sith Empire" && turf:GetTeam() != "Dark Side" ) || ( GetGlobalString( "T_FACTIONS.ConquestHost" ) == "Jedi Order" && turf:GetTeam() != "Light Side" ) || ( GetGlobalString( "T_FACTIONS.ConquestHost" ) == "Eternal Empire" && turf:GetTeam() != "Eternal Empire" ) then
								MsgAll( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "Conquest at " .. GetGlobalString( "T_FACTIONS.ConquestLocation" ) .. " over. The " .. GetGlobalString( "T_FACTIONS.ConquestHost" ) .. " lost!" )
								SetGlobalBool( "T_FACTIONS.ConquestActive", false )
								timer.Stop( "T_FACTIONS.PhaseTwo" )
								timer.Remove( "ConqCountdown" )
								net.Start( "T_FACTIONS.FactConqEnd" )
								net.Broadcast()
								T_FACTIONS.ConqCooldown()
							end
						end
					end
				else
					for _, turf in pairs( ents.FindByClass( "turf_point" ) ) do 
						if turf:GetTurfName() == GetGlobalString( "T_FACTIONS.ConquestLocation" ) then
							if ( GetGlobalString( "T_FACTIONS.ConquestHost" ) == "Sith Empire" && turf:GetTeam() != "Dark Side" ) || ( GetGlobalString( "T_FACTIONS.ConquestHost" ) == "Jedi Order" && turf:GetTeam() != "Light Side" ) then
								MsgAll( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "Conquest at " .. GetGlobalString( "T_FACTIONS.ConquestLocation" ) .. " over. The " .. GetGlobalString( "T_FACTIONS.ConquestHost" ) .. " lost!" )
								SetGlobalBool( "T_FACTIONS.ConquestActive", false )
								timer.Stop( "T_FACTIONS.PhaseTwo" )
								timer.Remove( "ConqCountdown" )
								net.Start( "T_FACTIONS.FactConqEnd" )
								net.Broadcast()
							elseif ( ( GetGlobalString( "T_FACTIONS.ConquestHost" ) == "Sith Empire" && turf:GetTeam() == "Dark Side" ) || ( GetGlobalString( "T_FACTIONS.ConquestHost" ) == "Jedi Order" && turf:GetTeam() == "Light Side" ) ) then
								MsgAll( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "Conquest at " .. GetGlobalString( "T_FACTIONS.ConquestLocation" ) .. " over. The " .. GetGlobalString( "T_FACTIONS.ConquestHost" ) .. " win!" )
								SetGlobalBool( "T_FACTIONS.ConquestActive", false )
								timer.Stop( "T_FACTIONS.PhaseTwo" )
								timer.Remove( "ConqCountdown" )
								net.Start( "T_FACTIONS.FactConqEnd" )
								net.Broadcast()
								T_FACTIONS.ConqCooldown()
							end
						end
					end
				end
			end )
		end
	end


	T_FACTIONS.ConqInit = function( ply, txt )
		local SplitStr = string.Explode( " ", txt )
		if string.lower( SplitStr[1] ) == "!" .. T_FACTIONS.ConquestConfig.ConquestCommand || string.lower( SplitStr[1] ) == "/" .. T_FACTIONS.ConquestConfig.ConquestCommand then
			if RPExtraTeams[ply:Team()].category == "Gray Jedi" then
				ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "Your faction cannot host conquests." )
				return ""
			end
			if timer.Exists( "RaidCountdown" ) || timer.Exists( "ConqCountdown" ) || timer.Exists( "SoloCountdown" ) then
				ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "There is currently an active raid or conquest. Please wait." )
				return ""
			end
			if timer.Exists( "ConqCooldown" ) then
				ply:SendMessage( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "Conquest cooldown is currently active. Try again later." )
				return ""
			end
			if ConqCooldown > CurTime() then
				ConqTimeLeft = math.abs( CurTime() - ConqCooldown )
				ply:SendMessage( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "There has already been a conquest. You must wait " .. string.FormattedTime( math.floor( ConqTimeLeft ), "%02i:%02i" ) )
				return ""
			end
			for k, v in pairs( T_FACTIONS.ConquestConfig.ConquestLocations ) do
				if string.lower( SplitStr[2] ) == string.lower( v.name ) then
					SetGlobalString( "T_FACTIONS.ConquestLocation", v.point )
					if !v.allowed[RPExtraTeams[ply:Team()].name] then
						ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "You either don't have access to this command or your job is not allowed to host a conquest at this location." )
						return ""
					end
					for _, turf in ipairs( ents.FindByClass( "turf_point" ) ) do
						if string.lower( v.point ) == string.lower( turf:GetTurfName() ) then
							if ( ply:getJobTable().faction == "Sith Empire" && turf:GetTeam() == "Dark Side" ) || ( ply:getJobTable().faction == "Jedi Order" && turf:GetTeam() == "Light Side" ) then
								ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "You cannot call a conquest on a capture point your faction already owns." )
								return ""
							end
							SetGlobalEntity( "T_FACTIONS.TurfPoint", turf )
						end
					end
					if !table.HasValue( T_FACTIONS.Conquest_Defenders, ply:SteamID() ) then
						table.insert( T_FACTIONS.Conquest_Defenders, ply:SteamID() )
						SetGlobalInt( "T_FACTIONS.ConquestPlayers", table.Count( T_FACTIONS.Conquest_Defenders ) )
					end
					SetGlobalString( "T_FACTIONS.ConquestHost", ply:getJobTable().faction )
					for _, pl in ipairs( player.GetAll() ) do
						if pl:getJobTable().faction == GetGlobalString( "T_FACTIONS.Defenders" ) then
							if pl:GetNWBool( "TInactive", false ) then
								table.insert( AFKCheckTbl, ply:Nick() )
								if table.Count( AFKCheckTbl ) < T_FACTIONS.ConquestConfig.TotalPlayers then
									ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "You cannot raid a faction which has less than " .. T_FACTIONS.RaidConfig.TotalPlayers .. " active players." )
									table.Empty( AFKCheckTbl )
									AFKCheckTbl = {}
									return ""
								end
							end
						end
						if pl:getJobTable().faction == ply:getJobTable().faction then
							if pl == ply then continue end
							net.Start( "T_FACTIONS.ConqInvite" )
								net.WriteString( v.point )
							net.Send( pl )
						end
					end
					timer.Simple( T_FACTIONS.ConquestConfig.TimeToAccept, function() 
						SetGlobalBool( "T_FACTIONS.ConquestActive", true )
						SetGlobalString( "T_FACTIONS.ConquestPhase", "Phase One" )
						SetGlobalInt( "T_FACTIONS.ConquestTimer", T_FACTIONS.ConquestConfig.PhaseOneTimer * 60 )
						net.Start( "T_FACTIONS.Conquesters" )
						net.Broadcast()
						T_FACTIONS.ConquestPhaseOne()
						T_FACTIONS.PhaseOneCountdown()
					end )
				end
			end
			return ""
		end
	end

	net.Receive( "T_FACTIONS.AddToConquest", function( len, ply )
	local id = tonumber( net.ReadString() )
		if ply:SteamID() == id then
			if !table.HasValue( T_FACTIONS.Conquest_Defenders, id ) then
				table.insert( T_FACTIONS.Conquest_Defenders, ply:SteamID() )
			end
		end
	end )

	hook.Add( "OnPlayerChangedTeam", "T_FACTIONS.ConqRemoveIDOnJobChange", function( ply, old, new ) 
		if table.HasValue( T_FACTIONS.Conquest_Defenders, ply:SteamID() ) then
			table.RemoveByValue( T_FACTIONS.Conquest_Defenders, ply:SteamID() )
			ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "You have been removed from the conquest due to changing jobs." )
			SetGlobalInt( "T_FACTIONS.ConquestPlayers", table.Count( T_FACTIONS.Conquest_Defenders ) )
			if GetGlobalInt( "T_FACTIONS.ConquestPlayers" ) <= 0 || table.IsEmpty( T_FACTIONS.Conquest_Defenders ) then
				net.Start( "T_FACTIONS.FactConqEnd" )
				net.Broadcast()
				timer.Remove( "ConqCountdown" )
				SetGlobalInt( "T_FACTIONS.ConquestPlayers", 0 )
				SetGlobalBool( "T_FACTIONS.ConquestActive", false )
				MsgAll( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "Conquest at " .. GetGlobalString( "T_FACTIONS.ConquestLocation" ) .. " over. The " .. GetGlobalString( "T_FACTIONS.ConquestHost" ) .. " lost!" )
			end
		end
	end )

	hook.Add( "PlayerDisconnected", "T_FACTIONS.ConqRemoveOnDC", function( ply ) 
		if table.HasValue( T_FACTIONS.Conquest_Defenders, ply:SteamID() ) then
			table.RemoveByValue( T_FACTIONS.Conquest_Defenders, ply:SteamID() )
			ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "You have been removed from the conquest due to changing jobs." )
			SetGlobalInt( "T_FACTIONS.ConquestPlayers", table.Count( T_FACTIONS.Conquest_Defenders ) )
			if GetGlobalInt( "T_FACTIONS.ConquestPlayers" ) <= 0 || table.IsEmpty( T_FACTIONS.Conquest_Defenders ) then
				net.Start( "T_FACTIONS.FactConqEnd" )
				net.Broadcast()
				timer.Remove( "ConqCountdown" )
				SetGlobalInt( "T_FACTIONS.ConquestPlayers", 0 )
				SetGlobalBool( "T_FACTIONS.ConquestActive", false )
				MsgAll( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "Conquest at " .. GetGlobalString( "T_FACTIONS.ConquestLocation" ) .. " over. The " .. GetGlobalString( "T_FACTIONS.ConquestHost" ) .. " lost!" )
			end
		end
	end )

	hook.Add( "PlayerDeath", "T_FACTIONS.MessyConquestCheck", function( vic, inf, att )
		if table.HasValue( T_FACTIONS.Conquest_Defenders, vic:SteamID() ) then
			table.RemoveByValue( T_FACTIONS.Conquest_Defenders, vic:SteamID() )
			SetGlobalInt( "T_FACTIONS.ConquestPlayers", table.Count( T_FACTIONS.Conquest_Defenders ) )
			if GetGlobalInt( "T_FACTIONS.ConquestPlayers" ) <= 0 || table.IsEmpty( T_FACTIONS.Conquest_Defenders ) then
				net.Start( "T_FACTIONS.FactConqEnd" )
				net.Broadcast()
				timer.Remove( "ConqCountdown" )
				timer.Stop( "T_FACTIONS.CheckConquestStatus" )
				SetGlobalInt( "T_FACTIONS.ConquestPlayers", 0 )
				SetGlobalBool( "T_FACTIONS.ConquestActive", false )
				MsgAll( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "Conquest at " .. GetGlobalString( "T_FACTIONS.ConquestLocation" ) .. " over. The " .. GetGlobalString( "T_FACTIONS.ConquestHost" ) .. " lost!" )
			end
		end
	end )

	hook.Add( "PlayerSay", "T_FACTIONS.ConquestFunc", T_FACTIONS.ConqInit )
end