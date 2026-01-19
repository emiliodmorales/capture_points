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
T_FACTIONS.CrystalConfig = T_FACTIONS.CrystalConfig || {}

local path = ( "SGN_Crystals/" .. string.lower( game.GetMap() ) )

T_FACTIONS.CrystalWrite = function()
	if !file.IsDir( path, "DATA" ) then
		file.CreateDir( path )
	end
	for _, ent in pairs( ents.FindByClass( "sgn_crystals" ) ) do 
		if file.Exists( path .. "/" .. ent:GetClass() .. "_" .. ent:EntIndex() .. ".txt", "DATA" ) then
			file.Delete( path .. "/" .. ent:GetClass() .. "_" .. ent:EntIndex() .. ".txt" )
		end
		file.Write( path .. "/" .. ent:GetClass() .. "_" .. ent:EntIndex() .. ".txt", util.TableToJSON( {
			position = ent:GetPos()
		} ) )
	end
end

T_FACTIONS.CrystalRead = function() 
	timer.Simple( 1, function()
		for k, v in pairs( file.Find( path .. "/*.txt", "DATA" ) ) do
			if file.Exists( path .. "/" .. v, "DATA" ) then
			local read = util.JSONToTable( file.Read( path .. "/" .. v, "DATA" ) )
			local SpawnCrystal = ents.Create( "sgn_crystals" )
				SpawnCrystal:SetPos( Vector( read.position ) )
				SpawnCrystal:Spawn()
			end
		end
	end )
end

T_FACTIONS.CrystalDelete = function( ent ) 
	if file.Exists( path .. "/" .. ent:GetClass() .. "_" .. ent:EntIndex() .. ".txt", "DATA" ) then
		file.Delete( path .. "/" .. ent:GetClass() .. "_" .. ent:EntIndex() .. ".txt" )
		ent.RemovedByTool = false
	end
end

T_FACTIONS.CrystalSpawn = function()
	timer.Create( "T_FACTIONS.DoCrystalSpawn", 5, 0, function()
		for _, files in pairs( file.Find( path .. "/*.txt", "DATA" ) ) do 
			local read = file.Read( path .. "/" .. files, "DATA" )
			for k, ent in pairs( ents.FindByClass( "sgn_crystals" ) ) do 
				if IsValid( ent ) || ent:GetPos() == read.position then continue end
				timer.Simple( math.random( 10, 20 ), function() 
				local spawn = ents.Create( "sgn_crystals" )
					spawn:SetPos( read.position )
					spawn:Spawn()
				end )
			end
		end
	end )
end

T_FACTIONS.CrystalSpawn()

T_FACTIONS.CrystalSave = function( ply, txt )
	local SplitStr = string.Explode( " ", txt )
	if string.lower( SplitStr[1] ) == "!" .. T_FACTIONS.CrystalConfig.SaveCommand || string.lower( SplitStr[1] ) == "/" .. T_FACTIONS.CrystalConfig.SaveCommand then
		if !T_FACTIONS.CrystalConfig.AllowedGroups[ply:GetUserGroup()] then
			ply:SendMsg( Color( 167, 66, 245 ), T_FACTIONS.CrystalConfig.Prefix .. " ", Color( 255, 255, 255 ), "You do not have access to this command." )
			return ""
		end
		T_FACTIONS.CrystalWrite()
		ply:SendMsg( Color( 167, 66, 245 ), "[SGN] ", Color( 255, 255, 255 ), "Crystal Formation positions saved successfully." )
		return ""
	elseif string.lower( SplitStr[1] ) == "/delete" then
		for k, v in pairs( file.Find( path .. "/*.txt", "DATA" ) ) do 
			file.Delete( path .. "/" .. v )
		end
		return ""
	end
end

hook.Add("InitPostEntity", "T_FACTIONS.SpawnOnLoad", T_FACTIONS.CrystalRead )
hook.Add("PostCleanupMap", "T_FACTIONS.SpawnOnCleanup", T_FACTIONS.CrystalRead )
hook.Add( "PlayerSay", "T_FACTIONS.SaveOnCommand", T_FACTIONS.CrystalSave )

hook.Add( "CanTool", "T_FACTIONS.DeleteOnRemove", function( ply, tr, name ) 
	if name == "remover" && tr.Entity:GetClass() == "sgn_crystals" then
		tr.Entity.RemovedByTool = true
		T_FACTIONS.CrystalDelete( tr.Entity )
	end
end )