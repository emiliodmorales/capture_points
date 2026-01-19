--[[
	sv_init.lua
	Let them be
	Secured.
	Contained.
	and
	Protected.
]]--
include( "sh_init.lua" );
Turf = Turf;

function Turf:CheckDirectory()
	if( !file.IsDir( "turfs", "DATA" ) ) then
		file.CreateDir( "turfs" );
	end;
end;

function Turf:LoadTurfs()
	self:CheckDirectory();
	if( file.Exists( "turfs/data.txt", "DATA" ) ) then
		self.Stored = util.JSONToTable( file.Read( "turfs/data.txt", "DATA" ) );
	end;
	self:SpawnTurfs();
end;

function Turf:SaveTurfs()
	Turf.Debug:Print( "Saving Turfs!" );
	self:CheckDirectory();
	self:UpdateStored();
	file.Write( "turfs/data.txt", util.TableToJSON( self.Stored ) );
end;

function Turf:UpdateStored()
	local map = game.GetMap();
	self.Stored[map] = {};
	for id,ent in pairs( ents.FindByClass( "turf_point" ) ) do
		self.Stored[map][ent:EntIndex()] = self:GetData( ent );
	end;
end;

function Turf:SpawnTurfs()
	local map = game.GetMap();
	local tab = self.Stored[map];
	if( tab ) then
		for id,entTab in pairs( tab ) do
			local turf = ents.Create( "Turf_Point" );
			turf:Spawn();
			if( turf.CPPISetOwner ) then
				turf:CPPISetOwner( Entity( 0 ) );
			end;
			turf:UpdateData( entTab );
		end;
	end;
end;

function Turf:SetSpectate( client, point )
	--Heh, thanks yori for making me so paranoid ;)
	if( point:GetClass() == "turf_point" ) then
		local owningTeam = point:GetTeam();
		local clientTeam = "N/A";
		if( self:DarkRPVersion() == "2.6.0" ) then
			clientTeam = client:getJobTable().name;
		else
			clientTeam = client:getJobTable().faction;
		end;
		if( clientTeam == owningTeam ) then
			timer.Simple( 0.25, function()
				if( !client:Alive() ) then
					client:Spectate( OBS_MODE_CHASE );
					client:SpectateEntity( point );
				end;
			end );
		end;
	end;
end;

function Turf:HandleSpawnpoint( client )
	if( !client.spawnPointID ) then
		client.spawnPointID = 1;
	end;
	local points = self:GetOwnedTurfs( client );
	if( #points > 0 ) then
		if( self.Config.SpawnAtTurf ) then
			local point = points[client.spawnPointID];
			if( point and point:IsValid() ) then
				self:SetSpectate( client, point );
				client.spawnPoint = point;
			end;
		end;
	end;
	if( self.Config.SpawnDelay ) then
		client.DeathTimer = CurTime() + self.Config.RespawnTime;
		Turf:NetMessage( client, "DeathTimer" );
		timer.Simple( self.Config.RespawnTime, function()
			if( !client:Alive() ) then
				client:Spawn();
			end;
		end );
	end;
end;

function Turf:HandleKillReward( client, victim )
	local vicTurf = victim:GetTurf();
	if( client == victim ) then
		return;
	end;
	if( vicTurf ) then
		if RPExtraTeams[client:Team()].faction == RPExtraTeams[victim:Team()].faction then
			return -- No rewards for team killing.
		end
		local vicTurfTeam = vicTurf:GetTeamID();
		if( vicTurfTeam == client:Team() ) then
			client:addMoney( T_FACTIONS.TurfConfig.KillReward );
			DarkRP.notify( client, 1, 3, "+$" .. T_FACTIONS.TurfConfig.KillReward .. " for Defending your Turf!" );
		else
			client:addMoney( T_FACTIONS.TurfConfig.KillReward );
			DarkRP.notify( client, 1, 3, "+$" .. T_FACTIONS.TurfConfig.KillReward .. " for Raiding a Turf!" );
		end;
	end;


	--Either the client is killing someone in their turf
	--Or they're killing someone in a turf they want
end;


/*
	HOOKS:
*/

--Load the turfs initially
function Turf.Hooks:InitPostEntity()
	self:LoadTurfs();
end;



function Turf.Hooks:PreCleanupMap()
	self.Cleanup = true;
end;



--Reload the turfs if the map is cleaned up
function Turf.Hooks:PostCleanupMap()
	self:LoadTurfs();
	self.Cleanup = false;
end;



--Save the turfs when a player drops a turf_point
function Turf.Hooks:PhysgunDrop( client, ent )
	if( ent:GetClass() == "turf_point" ) then
		local phys = ent:GetPhysicsObject();
		if( phys:IsValid() ) then
			phys:EnableMotion( false );
		end;
		self:SaveTurfs();
	end;
end;



--Make sure we know not to overwrite the save
function Turf.Hooks:ShutDown()
	self.ShuttingDown = true;
end;



--Save the turfs if we aren't shutting down
function Turf.Hooks:EntityRemoved( ent )
	if( ent:GetClass() == "turf_point" ) then
		if( !self.ShuttingDown and !self.Cleanup ) then
			if( ent.ShouldRespawn ) then
				local index = ent:EntIndex();
				local map = game.GetMap();
				local entTable = self.Stored[map][index];
				if( entTable ) then
					local turf = ents.Create( "turf_point" );
					turf:Spawn();
					if( turf.CPPISetOwner ) then
						turf:CPPISetOwner( Entity( 0 ) );
					end;
					turf:UpdateData( entTable );
				end;
			end;
		end;
	end;
end;



--Save the turf if someone spawns one, theoretically shouldn't happen
function Turf.Hooks:PlayerSpawnedSENT( client, ent )
	if( ent:GetClass() == "turf_point" ) then
		self:SaveTurfs();
	end;
end;



--Stop the player from respawning
function Turf.Hooks:PlayerDeathThink( client )
	if( self.Config.SpawnDelay ) then
		if( client.DeathTimer ) then
			if( CurTime() < client.DeathTimer ) then
				return false;
			end;
		end;
	end;
end;



--Handle respawning and kill rewards
function Turf.Hooks:PlayerDeath( client, inflictor, attacker )
	self:HandleSpawnpoint( client );
	self:HandleKillReward( attacker, client );
end;



--Stop turfs from despawning on player disconnect
function Turf.Hooks:PlayerDisconnected( client )
	for _,ent in pairs( ents.FindByClass( "turf_point" ) ) do
		local owner = ent:CPPIGetOwner();
		if( owner == client ) then
			ent.ShouldRespawn = true;
		end;
	end;
end;



function Turf.Hooks:PlayerSpawn( client )
	if( self.Config.SpawnAtTurf ) then
		if( client.spawnPoint and client.spawnPoint:IsValid() ) then
			timer.Simple( 0.1, function()
				local radius = client.spawnPoint:GetRadius();
				local spawnPos = client.spawnPoint:GetPos() + Vector( math.random( -radius, radius ), math.random( -radius, radius ), 0 );
				client:SetPos( spawnPos );
				client.spawnPoint = nil;
			end );
		end;
	end;
end;



function Turf.Hooks:KeyPress( client, key )
	if( !client:Alive() ) then
		if( self.Config.SpawnAtTurf ) then
			if( key == IN_ATTACK or key == IN_ATTACK2 ) then
				local points = self:GetOwnedTurfs( client );
				local count = #points;
				if( count > 0 ) then
					local spawnID = client.spawnPointID or 1;
					local changeVal = 1;
					if( key == IN_ATTACK ) then
						spawnID = spawnID + 1;
						if( spawnID > count ) then
							spawnID = 1;
						end;
					else
						spawnID = spawnID - 1;
						if( spawnID < 1 ) then
							spawnID = count;
						end;
					end;
					client.spawnPoint = points[spawnID];
					self:SetSpectate( client, points[spawnID] );
					client.spawnPointID = spawnID;
				end;
			end;
		end;
	end;
end;



--Pay the player per turf they have
function Turf.Hooks:playerGetSalary( client, amount )
	local turfs = self:GetOwnedTurfs( client );
	if( #turfs > 0 ) then
		local mult = self.Config.TurfMultiplier;
		local money = #turfs * mult;
		local pay = money + amount;
		local text = "turf";
		if( #turfs > 1 ) then
			text = "turfs";
		end;
		return false,
		"Payday! Recieved $" .. amount .. " and $" .. money .. " for owning " .. #turfs .. " " .. text .. "!",
		pay;
	end;
end;


/*
	NETS:
*/