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

local NewHolo = ""

hook.Add( "PlayerDeath", "T-FACTIONS.CreateNewHolo", function( vic, inf, att ) 
	if IsValid( vic ) then
		if vic:GetNWBool( "has_jedi_holo", true ) then
			vic:SetNWBool( "has_jedi_holo", false )
			local JHolo = ents.Create( "jediholo" )
			JHolo:SetPos( vic:GetPos() + Vector( math.random( 10, 15 ), math.random( 10, 15 ), 0 ) )
			JHolo:Spawn()
			NewHolo = "Jedi Holocron"
			MsgAll( Color( 167, 66, 245 ), "[T-FACTIONS] ", Color( 255, 255, 255 ), vic:Nick() .. " has dropped the " .. NewHolo .. "!" )
		elseif vic:GetNWBool( "has_sith_holo", true ) then
			vic:SetNWBool( "has_sith_holo", false )
			local SHolo = ents.Create( "sithholo" )
			SHolo:SetPos( vic:GetPos() + Vector( math.random( 10, 15 ), math.random( 10, 15 ), 0 ) )
			SHolo:Spawn()
			NewHolo = "Sith Holocron"
			MsgAll( Color( 167, 66, 245 ), "[T-FACTIONS] ", Color( 255, 255, 255 ), vic:Nick() .. " has dropped the " .. NewHolo .. "!" )
		end
	end
end )

hook.Add( "PlayerInitialSpawn", "T-FACTIONS.DefaultHoloBools", function( ply ) 
	ply:SetNWBool( "has_jedi_holo", false )
	ply:SetNWBool( "has_sith_holo", false )
	ply:SetNWBool( "has_ee_holo", false )
end )

hook.Add( "PlayerSpawn", "T-FACTIONS.ResetHoloBools", function( ply ) 
	ply:SetNWBool( "has_jedi_holo", false )
	ply:SetNWBool( "has_sith_holo", false )
	ply:SetNWBool( "has_ee_holo", false )
end )