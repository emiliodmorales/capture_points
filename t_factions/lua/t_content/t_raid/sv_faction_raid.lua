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
T_FACTIONS.RaidConfig = T_FACTIONS.RaidConfig || {}

-- Debug tries
local tries = 0

-- Wait timers
local RaidCooldown = 0

--[[
----------------------------------------------------------
IMPORTANT GLOBALS - DO NOT REMOVE.
----------------------------------------------------------
Var Name | Type | Context
----------------------------------------------------------
T_FACTIONS.FactRaidTimer | Int | Faction Raid Timer.
T_FACTIONS.RaidActive | Bool | Raid active or not.
T_FACTIONS.RaidWinner | String | Who won the raid.
T_FACTIONS.Defenders | String | Raid defenders.
T_FACTIONS.Attackers | String | Raid attackers.
T_FACTIONS.ActiveRaiders | Int | Number of attackers for the raid.
----------------------------------------------------------
--]]

local AFKCheckTbl = {}
local TotalTbl = {}

if SERVER then
	-- Net strings
	util.AddNetworkString( "T_FACTIONS.FactRaidEnd" ) -- Used
	util.AddNetworkString( "T_FACTIONS.RaidInvite" ) -- Used
	util.AddNetworkString( "T_FACTIONS.FactionRaiders" ) -- Used
	util.AddNetworkString( "T_FACTIONS.AddToRaid" ) -- Used

	T_FACTIONS.RaidCountdown = function() 
		timer.Create( "RaidCountdown", 1, T_FACTIONS.RaidConfig.FactionRaidTimer * 60, function() 
			SetGlobalInt( "T_FACTIONS.FactRaidTimer", GetGlobalInt( "T_FACTIONS.FactRaidTimer" ) - 1 )
		end )
		net.Start( "T_FACTIONS.FactionRaiders" )
		net.Broadcast()
	end

	-- Constant timer to check who wins, this function is so messy but I'm so tired.
	T_FACTIONS.RaidCheck = function() 
		if GetGlobalBool( "T_FACTIONS.RaidActive", true ) then
			timer.Create( "T_FACTIONS.CheckRaidStatus", 1, 0, function() 
				if GetGlobalInt( "T_FACTIONS.FactRaidTimer" ) > 0 then
					for k, ent in pairs( ents.FindByClass( "turf_point" ) ) do 
						if IsValid( ent ) then
							for k2, ply in pairs( ents.FindInSphere( ent:GetPos(), ent:GetRadius() ) ) do 
								if ply:IsPlayer() && ply:Alive() then
									if ply:getJobTable().faction == GetGlobalString( "T_FACTIONS.Attackers" ) then
										if ply:getJobTable().faction == "Sith Empire" then
											if ply:GetNWBool( "has_jedi_holo", true ) then
												if ent:GetTurfName() == T_FACTIONS.RaidConfig.TythonWinPoint then
													SetGlobalBool( "T_FACTIONS.RaidActive", false )
													SetGlobalString( "T_FACTIONS.RaidWinner", ply:getJobTable().faction )
													ply:SetNWBool( "has_jedi_holo", false )
													timer.Stop( "T_FACTIONS.CheckRaidStatus" )
													timer.Remove( "RaidCountdown" )
													if !table.IsEmpty( T_FACTIONS.Faction_Raiders ) then
														table.Empty( T_FACTIONS.Faction_Raiders )
													end
													net.Start( "T_FACTIONS.FactRaidEnd" )
													net.Broadcast()
													MsgAll( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "The raid on The " .. GetGlobalString( "T_FACTIONS.Defenders" ) .. " is over. The " .. GetGlobalString( "T_FACTIONS.Attackers" ) .. " win!" )
													for num, data in pairs( ents.FindByClass( "jedi_deposit" ) ) do
														data:Remove() 
														data:Initialize()
													end
													RaidCooldown = CurTime() + T_FACTIONS.RaidConfig.FactionRaidCooldown * 60
													SetGlobalString( "T_FACTIONS.Defenders", nil )
													SetGlobalString( "T_FACTIONS.Attackers", nil )
												end
											end
										elseif ply:getJobTable().faction == "Jedi Order" then
											if ply:GetNWBool( "has_sith_holo", true ) then
												if ent:GetTurfName() == T_FACTIONS.RaidConfig.KorribanWinPoint then
													SetGlobalBool( "T_FACTIONS.RaidActive", false )
													SetGlobalString( "T_FACTIONS.RaidWinner", ply:getJobTable().faction )
													ply:SetNWBool( "has_sith_holo", false )
													timer.Stop( "T_FACTIONS.CheckRaidStatus" )
													timer.Remove( "RaidCountdown" )
													if !table.IsEmpty( T_FACTIONS.Faction_Raiders ) then
														table.Empty( T_FACTIONS.Faction_Raiders )
													end
													net.Start( "T_FACTIONS.FactRaidEnd" )
													net.Broadcast()
													MsgAll( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "The raid on The " .. GetGlobalString( "T_FACTIONS.Defenders" ) .. " is over. The " .. GetGlobalString( "T_FACTIONS.Attackers" ) .. " win!" )
													for num, data in pairs( ents.FindByClass( "sith_deposit" ) ) do
														data:Remove() 
														data:Initialize()
													end
													RaidCooldown = CurTime() + T_FACTIONS.RaidConfig.FactionRaidCooldown * 60
													SetGlobalString( "T_FACTIONS.Defenders", nil )
													SetGlobalString( "T_FACTIONS.Attackers", nil )
												end
											end 
										end
									end
								end
							end
						end
					end
				else
					SetGlobalBool( "T_FACTIONS.RaidActive", false )
					SetGlobalString( "T_FACTIONS.RaidWinner", GetGlobalString( "T_FACTIONS.Defenders" ) )
					timer.Stop( "T_FACTIONS.CheckRaidStatus" )
					timer.Remove( "RaidCountdown" )
					net.Start( "T_FACTIONS.FactRaidEnd" )
					net.Broadcast()
					if !table.IsEmpty( T_FACTIONS.Faction_Raiders ) then
						table.Empty( T_FACTIONS.Faction_Raiders )
					end
					for _, ply in ipairs( player.GetAll() ) do
						if ply:GetNWBool( "has_jedi_holo", true ) then
							ply:SetNWBool( "has_jedi_holo", false )
						elseif ply:GetNWBool( "has_sith_holo", true ) then
							ply:SetNWBool( "has_sith_holo", false )
						end
					end
					for _, data in ipairs( ents.FindByClass( "*_deposit" ) ) do 
						data:Initialize()
					end
					MsgAll( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "The raid on The " .. GetGlobalString( "T_FACTIONS.Defenders" ) .. " is over. The " .. GetGlobalString( "T_FACTIONS.Defenders" ) .. " win!" )
					RaidCooldown = CurTime() + T_FACTIONS.RaidConfig.FactionRaidCooldown * 60
					SetGlobalString( "T_FACTIONS.Defenders", nil )
					SetGlobalString( "T_FACTIONS.Attackers", nil )
				end
			end )
		end
	end

	-- Main Raid func
	T_FACTIONS.RaidInit = function( ply, txt )
		local SplitStr = string.Explode( " ", txt )
		if string.lower( SplitStr[1] ) == "!" .. T_FACTIONS.RaidConfig.FactionRaidCommand || string.lower( SplitStr[1] ) == "/" .. T_FACTIONS.RaidConfig.FactionRaidCommand then
			if SplitStr[2] == "" || SplitStr[2] == nil then
				ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "Please input a valid faction name." )
				return ""
			end
			if !T_FACTIONS.RaidConfig.AllowedJobs[RPExtraTeams[ply:Team()].name] then
				ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "You do not have access to this command." )
				return ""
			end
			-- There's an active raid or conquest.
			if timer.Exists( "RaidCountdown" ) || timer.Exists( "ConqCountdown" ) then
				ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "There is already an active raid or conquest. Please wait." )
				return ""
			end
			if RaidCooldown > CurTime() then
				CDTimeLeft = math.abs( CurTime() - RaidCooldown )
				ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "There has already been a raid. Cooldown Remaining - " .. string.FormattedTime( math.floor( CDTimeLeft ), "%02i:%02i" ) )
				return ""
			end
			SetGlobalInt( "T_FACTIONS.FactRaidTimer", T_FACTIONS.RaidConfig.FactionRaidTimer * 60 )
			for k, v in ipairs( T_FACTIONS.RaidConfig.Factions ) do
				if string.lower( SplitStr[2] ) == string.lower( v.name ) then
					if ply:getJobTable().faction == v.display then
						ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "You cannot raid your own faction." )
						return ""
					end
					if !table.HasValue( T_FACTIONS.Faction_Raiders, ply:SteamID() ) then
						table.insert( T_FACTIONS.Faction_Raiders, ply:SteamID() )
						SetGlobalInt( "T_FACTIONS.ActiveRaiders", table.Count( T_FACTIONS.Faction_Raiders ) )
					end
					SetGlobalString( "T_FACTIONS.Defenders", v.display )
					SetGlobalString( "T_FACTIONS.Attackers", ply:getJobTable().faction )
					for k2, pl in ipairs( player.GetAll() ) do
						if pl:getJobTable().faction == GetGlobalString( "T_FACTIONS.Defenders" ) then
							table.insert( TotalTbl, ply:Nick() )
							if table.Count( TotalTbl ) < T_FACTIONS.RaidConfig.TotalPlayers then
								ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "There isn't enough players online/active for your faction to raid." )
								table.Empty( TotalTbl )
								TotalTbl = {}
								return ""
							end
							if pl:GetNWBool( "TInactive", false ) then
								table.insert( AFKCheckTbl, ply:Nick() )
								if table.Count( AFKCheckTbl ) < T_FACTIONS.RaidConfig.TotalPlayers then
									ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "You cannot raid a faction which has less than " .. T_FACTIONS.RaidConfig.TotalPlayers .. " active players." )
									table.Empty( AFKCheckTbl )
									AFKCheckTbl = {}
									return ""
								end
							end
						end
						if RPExtraTeams[pl:Team()].faction == RPExtraTeams[ply:Team()].faction then
							if pl == ply then continue end
							net.Start( "T_FACTIONS.RaidInvite" )
							net.Send( pl )
							table.insert( T_FACTIONS.Faction_Raiders, ply:SteamID() )
						end
					end
					timer.Simple( T_FACTIONS.RaidConfig.TimeToAccept, function()
						SetGlobalBool( "T_FACTIONS.RaidActive", true )
						net.Start( "T_FACTIONS.FactionRaiders" )
							net.WriteString( GetGlobalString( "T_FACTIONS.Attackers" ) )
							net.WriteString( GetGlobalString( "T_FACTIONS.Defenders" ) )
						net.Broadcast()
						T_FACTIONS.RaidCheck()
						T_FACTIONS.RaidCountdown()
						print( GetGlobalString( "T_FACTIONS.Defenders" ) )
						print( GetGlobalString( "T_FACTIONS.Attackers" ) )
					end )
					return ""
				end
			end
			SetGlobalInt( "T_FACTIONS.ActiveRaiders", table.Count( T_FACTIONS.Faction_Raiders ) )
			return ""
		end
	end

	net.Receive( "T_FACTIONS.AddToRaid", function( len, ply )
	local id = tonumber( net.ReadString() )
		if ply:SteamID() == id then
			if !table.HasValue( T_FACTIONS.Faction_Raiders, id ) then
				table.insert( T_FACTIONS.Faction_Raiders, ply:SteamID() )
			end
		end
	end )

	hook.Add( "OnPlayerChangedTeam", "T_FACTIONS.RemoveOnJobChange", function( ply, old, new ) 
		if table.HasValue( T_FACTIONS.Faction_Raiders, ply:SteamID() ) then
			table.RemoveByValue( T_FACTIONS.Faction_Raiders, ply:SteamID() )
			SetGlobalInt( "T_FACTIONS.ActiveRaiders", table.Count( T_FACTIONS.Faction_Raiders ) )
			if GetGlobalInt( "T_FACTIONS.ActiveRaiders" ) <= 0 || table.IsEmpty( T_FACTIONS.Faction_Raiders ) then
				SetGlobalBool( "T_FACTIONS.RaidActive", false )
				net.Start( "T_FACTIONS.FactRaidEnd" )
				net.Broadcast()
				timer.Remove( "RaidCountdown" )
				SetGlobalInt( "T_FACTIONS.ActiveRaiders", 0 )
				MsgAll( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "The raid on The " .. GetGlobalString( "T_FACTIONS.Defenders" ) .. " is over. The " .. GetGlobalString( "T_FACTIONS.Defenders" ) .. " win!" )
				print( "Table count is now " .. table.Count( T_FACTIONS.Faction_Raiders ) )
				RaidCooldown = CurTime() + T_FACTIONS.RaidConfig.FactionRaidCooldown * 60
				SetGlobalString( "T_FACTIONS.Defenders", nil )
				SetGlobalString( "T_FACTIONS.Attackers", nil )
			end
		end
	end )

	hook.Add( "PlayerDisconnected", "T_FACTIONS.RaidRemoveOnDC", function( ply ) 
		if table.HasValue( T_FACTIONS.Faction_Raiders, ply:SteamID() ) then
			table.RemoveByValue( T_FACTIONS.Faction_Raiders, ply:SteamID() )
			SetGlobalInt( "T_FACTIONS.ActiveRaiders", table.Count( T_FACTIONS.Faction_Raiders ) )
			if GetGlobalInt( "T_FACTIONS.ActiveRaiders" ) <= 0 || table.IsEmpty( T_FACTIONS.Faction_Raiders ) then
				SetGlobalBool( "T_FACTIONS.RaidActive", false )
				net.Start( "T_FACTIONS.FactRaidEnd" )
				net.Broadcast()
				timer.Remove( "RaidCountdown" )
				SetGlobalInt( "T_FACTIONS.ActiveRaiders", 0 )
				MsgAll( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "The raid on The " .. GetGlobalString( "T_FACTIONS.Defenders" ) .. " is over. The " .. GetGlobalString( "T_FACTIONS.Defenders" ) .. " win!" )
				print( "Table count is now " .. table.Count( T_FACTIONS.Faction_Raiders ) )
				RaidCooldown = CurTime() + T_FACTIONS.RaidConfig.FactionRaidCooldown * 60
				SetGlobalString( "T_FACTIONS.Defenders", nil )
				SetGlobalString( "T_FACTIONS.Attackers", nil )
			end
		end
	end )

	hook.Add( "PlayerDeath", "T_FACTIONS.RemoveOnDeath", function( vic, inf, att )
		if table.HasValue( T_FACTIONS.Faction_Raiders, vic:SteamID() ) then
			table.RemoveByValue( T_FACTIONS.Faction_Raiders, vic:SteamID() )
			SetGlobalInt( "T_FACTIONS.ActiveRaiders", table.Count( T_FACTIONS.Faction_Raiders ) )
			if GetGlobalInt( "T_FACTIONS.ActiveRaiders" ) <= 0 || table.IsEmpty( T_FACTIONS.Faction_Raiders ) then
				SetGlobalBool( "T_FACTIONS.RaidActive", false )
				net.Start( "T_FACTIONS.FactRaidEnd" )
				net.Broadcast()
				timer.Remove( "RaidCountdown" )
				SetGlobalInt( "T_FACTIONS.ActiveRaiders", 0 )
				MsgAll( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "The raid on The " .. GetGlobalString( "T_FACTIONS.Defenders" ) .. " is over. The " .. GetGlobalString( "T_FACTIONS.Defenders" ) .. " win!" )
				print( "Table count is now " .. table.Count( T_FACTIONS.Faction_Raiders ) )
				RaidCooldown = CurTime() + T_FACTIONS.RaidConfig.FactionRaidCooldown * 60
				SetGlobalString( "T_FACTIONS.Defenders", nil )
				SetGlobalString( "T_FACTIONS.Attackers", nil )
			end
		end
	end )

	hook.Add( "PlayerSay", "T_FACTIONS.RaidFunc", T_FACTIONS.RaidInit )

end