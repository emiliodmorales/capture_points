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

if CLIENT then return end

count = count || {}

local SoloCooldown = 0

-- Net Strings
util.AddNetworkString( "T_FACTIONS.FactionSolo" )
util.AddNetworkString( "T_FACTIONS.SoloActive" )
util.AddNetworkString( "T_FACTIONS.BroadcastToAll" )
util.AddNetworkString( "T_FACTIONS.SoloRaidEnd" )

T_FACTIONS.SoloCountdown = function()
	if GetGlobalBool( "T_FACTIONS.SoloRaidActive", true ) then
		timer.Create( "SoloCountdown", 1, T_FACTIONS.SoloConfig.SoloRaidTimer * 60, function() 
			SetGlobalInt( "T_FACTIONS.SoloTimer", GetGlobalInt( "T_FACTIONS.SoloTimer" ) - 1 )
		end )
		net.Start( "T_FACTIONS.BroadcastToAll" )
		net.Broadcast()
	end
end

T_FACTIONS.SoloCheck = function()
	if GetGlobalBool( "T_FACTIONS.SoloRaidActive", true ) then
		timer.Create( "T_FACTIONS.SoloBegin", 2, 0, function() 
			if GetGlobalInt( "T_FACTIONS.SoloTimer" ) <= 0 then
				timer.Stop( "T_FACTIONS.SoloBegin" )
				timer.Remove( "SoloCountdown" )
				net.Start( "T_FACTIONS.SoloRaidEnd" )
				net.Broadcast()
				SetGlobalBool( "T_FACTIONS.SoloRaidActive", false )
				MsgAll( Color( 167, 66, 245 ), "[T-FACTIONS Solo Raid] ", Color( 255, 255, 255 ), "Solo raid on ", Color( 0, 100, 255 ), tgt, Color( 255, 255, 255 ), " is now over. ", Color( 0, 100, 255 ), att, Color( 255, 255, 255 ), " has failed!" )
				SoloCooldown = CurTime() + T_FACTIONS.SoloConfig.SoloCooldown * 60
			end
		end )
	end
end

T_FACTIONS.SoloInit = function( ply, txt )
	if string.lower( txt ) == "/" .. T_FACTIONS.SoloConfig.RaidCommand || string.lower( txt ) == "!" .. T_FACTIONS.SoloConfig.RaidCommand then
		if !T_FACTIONS.SoloConfig.AllowedJobs[ply:getJobTable().name] then
			ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.SoloConfig.Prefix .. " ", Color( 255, 255, 255 ), "You do not have access to this command." )
			return ""
		end
		if SoloCooldown > CurTime() then
			CDTimeLeft = math.abs( CurTime() - SoloCooldown )
			ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.SoloConfig.Prefix .. " ", Color( 255, 255, 255 ), "There has already been a solo raid. Cooldown Remaining - " .. string.FormattedTime( math.floor( CDTimeLeft ), "%02i:%02i" ) )
			return ""
		end
		for _, pl in ipairs( player.GetAll() ) do 
			if IsValid( pl ) then
				for k, v in ipairs( T_FACTIONS.SoloConfig.SoloJobs ) do
					if pl == ply then continue end
					if pl:GetNWBool("TInactive", false ) then continue end
					if v.name then
						if pl:getJobTable().name == v.name then
							table.insert( count, pl:getJobTable().name )
						end
					end
				end
			end
		end
		net.Start( "T_FACTIONS.FactionSolo" )
			net.WriteTable( count )
		net.Send( ply )
		timer.Simple( 1, function() 
			table.Empty( count )
		end )
		return ""
	end
end

net.Receive( "T_FACTIONS.SoloActive", function( len, ply ) 
	att = net.ReadString()
	tgt = net.ReadString()
	creds = net.ReadInt( 32 )
	xp = net.ReadInt( 32 )
	MsgAll( Color( 167, 66, 245 ), "[T-FACTIONS Solo Raid] ", Color( 0, 100, 255 ), att, Color( 255, 255, 255 ), " is solo raiding ", Color( 0, 100, 255 ), tgt, Color( 255, 255, 255 ), "!" )
	SetGlobalInt( "T_FACTIONS.SoloTimer", T_FACTIONS.SoloConfig.SoloRaidTimer * 60 )
	SetGlobalBool( "T_FACTIONS.SoloRaidActive", true )
	T_FACTIONS.SoloCountdown()
	T_FACTIONS.SoloCheck()
end )

hook.Add( "PlayerDisconnected", "T_FACTIONS.ResetOnDC", function( ply ) 
	if GetGlobalBool( "T_FACTIONS.SoloRaidActive", true ) then
		if GetGlobalInt( "T_FACTIONS.SoloTimer" ) > 0 then
			if ply:Nick() == att || ply:Nick() == tgt then
				timer.Stop( "T_FACTIONS.SoloBegin" )
				timer.Remove( "SoloCountdown" )
				net.Start( "T_FACTIONS.SoloRaidEnd" )
				net.Broadcast()
				SetGlobalBool( "T_FACTIONS.SoloRaidActive", false )
				MsgAll( Color( 167, 66, 245 ), "[T-FACTIONS Solo Raid] ", Color( 255, 255, 255 ), "Solo Raid has been reset due to the raider or target disconnecting." )
			end
		end
	end
end )

hook.Add( "PlayerDeath", "T_FACTIONS.Solo.CheckDeath", function( vic, inf, attacker ) 
	if GetGlobalBool( "T_FACTIONS.SoloRaidActive", true ) then
		if GetGlobalInt( "T_FACTIONS.SoloTimer" ) > 0 then
			if attacker:Nick() == att then
				if vic:Nick() == tgt then
					timer.Stop( "T_FACTIONS.SoloBegin" )
					timer.Remove( "SoloCountdown" )
					net.Start( "T_FACTIONS.SoloRaidEnd" )
					net.Broadcast()
					SetGlobalBool( "T_FACTIONS.SoloRaidActive", false )
					MsgAll( Color( 167, 66, 245 ), "[T-FACTIONS Solo Raid] ", Color( 0, 100, 255 ), att, Color( 255, 255, 255 ), " has defeated ", Color( 0, 100, 255 ), tgt, Color( 255, 255, 255 ), " during their solo raid!" )
					attacker:addMoney( creds )
					attacker:AddSkillXP( xp )
					SoloCooldown = CurTime() + T_FACTIONS.SoloConfig.SoloCooldown * 60
				end
			end
		end
	end
end )

hook.Add( "PlayerSay", "T_FACTIONS.SoloFunc", T_FACTIONS.SoloInit )