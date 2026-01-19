ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Turf Point"
ENT.Author = "Matt Anderson"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:UpdateData( dataTab )
	self:SetPos( dataTab.pos );
	self:SetAngles( dataTab.ang );
	self:SetRadius( dataTab.radius );
	self:SetTurfName( dataTab.name );
	self:SetRadiusColor( dataTab.color );
	for name,bool in pairs( dataTab.teams ) do
		self:SetAllowedTeam( name, bool );
	end;
	self:SetDrawPlate( dataTab.drawPlate );
end;

function ENT:SetDrawPlate( bool )
	if( SERVER ) then
		if( !bool ) then
			self:SetRenderMode( 1 );
			self:SetColor( Color( 255, 255, 255, 0 ) );
		else
			self:SetRenderMode( 0 );
			self:SetColor( Color( 255, 255, 255, 255 ) );
		end;
	end;
end;

function ENT:GetAllowedTeam( teamName )
	if( self.AllowedTeams == nil or self.AllowedTeams ~= nil and self.AllowedTeams[teamName] == nil ) then
		return self:GetNetworkedBool( "Allowed_Team_" .. teamName, false );
	end;
	return ( self.AllowedTeams[teamName] == true );
end;

function ENT:SetAllowedTeam( teamName, bool )
	self.AllowedTeams[teamName] = bool;
	self:SetNetworkedBool( "Allowed_Team_" .. teamName, bool );
end;

function ENT:SetRadiusColor( col )
	self:SetNetworkedInt( "Radius_Color_R", col.r );
	self:SetNetworkedInt( "Radius_Color_G", col.g );
	self:SetNetworkedInt( "Radius_Color_B", col.b );
end;

function ENT:GetRadiusColor()
	local r = self:GetNetworkedInt( "Radius_Color_R" );
	local g = self:GetNetworkedInt( "Radius_Color_G" );
	local b = self:GetNetworkedInt( "Radius_Color_B" );
	local a = self:GetNetworkedInt( "Radius_Color_A" );
	return Color( r, g, b, a );
end;

function ENT:GetRadius()
	return self:GetNetworkedInt( "Radius" );
end;

function ENT:SetRadius( rad )
	self:SetNetworkedInt( "Radius", rad );
end;

function ENT:SetTurfName( name )
	self:SetNetworkedString( "Name", name );
end;

function ENT:GetTurfName()
	return self:GetNetworkedString( "Name" );
end;

function ENT:SetPercentage( int )
	self:SetNetworkedInt( "Percentage", int );
end;

function ENT:GetPercentage()
	return self:GetNetworkedInt( "Percentage" );
end;

function ENT:SetCaptured( bool )
	self:SetNetworkedBool( "Captured", bool );
end;

function ENT:GetCaptured()
	return self:GetNetworkedBool( "Captured" );
end;

function ENT:SetTeam( teamName )
	self:SetNetworkedString( "Team", teamName );
end;

function ENT:GetTeam()
	return self:GetNetworkedString( "Team" );
end;

function ENT:SetCapturingTeam( teamID )
	self:SetNetworkedInt( "CapturingTeamID", teamID );
end;

function ENT:GetCapturingTeam()
	return self:GetNetworkedInt( "CapturingTeamID", 0 );
end;

function ENT:SetTeamID( id )
	self:SetNetworkedInt( "TeamID", id );
end;

function ENT:GetTeamID()
	return self:GetNetworkedInt( "TeamID" );
end;

function ENT:SetRadiusColor( col )
	self:SetNetworkedVector( "Color", Vector( col.r, col.g, col.b ) );
end;

function ENT:GetRadiusColor()
	local col = self:GetNetworkedVector( "Color" );
	return Color( col.x, col.y, col.z );
end;

function ENT:GetClients()
	local clients = {};
	local radius = self:GetRadius();
	for _,ent in pairs( ents.FindInSphere( self:GetPos(), radius ) ) do
		if( ent:IsPlayer() and ent:Alive() and !ent:InVehicle() ) then
			local jobTable = ent:getJobTable();
			local teamName = "N/A";
			if( !Turf.Config.UseCustomTeams ) then
				if( Turf:DarkRPVersion() == "2.6.0" ) then
					teamName = jobTable.name;
				else
					teamName = jobTable.faction;
				end;
			else
				for name,teamTab in pairs( T_FACTIONS.TurfConfig.Teams ) do
					if( table.HasValue( teamTab, RPExtraTeams[ent:Team()].faction ) ) then
						teamName = name;
						break;
					end;
				end;
			end;
			if( self:GetAllowedTeam( teamName ) ) then
				table.insert( clients, ent );
			end;
		end;
	end;
	if( CLIENT ) then
		local client = LocalPlayer();
		if( client:GetPos():Distance( self:GetPos() ) <= radius ) then
			local jobTable = client:getJobTable();
			local teamName = "N/A";
			if( !Turf.Config.UseCustomTeams ) then
				if( Turf:DarkRPVersion() == "2.6.0" ) then
					teamName = jobTable.name;
				else
					teamName = jobTable.faction;
				end;
			else
				for name,teamTab in pairs( T_FACTIONS.TurfConfig.Teams ) do
					if( table.HasValue( teamTab, RPExtraTeams[client:Team()].faction ) ) then
						teamName = name;
						break;
					end;
				end;
			end;
			if( self:GetAllowedTeam( teamName ) ) then
				if( client:Alive() and !table.HasValue( clients, client ) and !client:InVehicle() ) then
					table.insert( clients, client );
				end;
			end;
		end;
	end;
	return clients;
end;

function ENT:GetMajorityTeam()
	local clients = {};
	local radius = self:GetRadius();
	local majorityTeam = "N/A";
	local maxCount = 0;
	for _,ent in pairs( ents.FindInSphere( self:GetPos(), radius ) ) do
		if( ent:IsPlayer() and ent:Alive() and !ent:InVehicle() ) then
			local jobTab;
			local teamName = "N/A";
			if( !Turf.Config.UseCustomTeams ) then
				jobTab = ent:getJobTable();
				if( Turf:DarkRPVersion() == "2.6.0" ) then
					teamName = jobTab.name;
				else
					teamName = jobTab.category;
				end;
			else
				for name,teamTab in pairs( T_FACTIONS.TurfConfig.Teams ) do
					if( table.HasValue( teamTab, RPExtraTeams[ent:Team()].faction ) ) then
						teamName = name;
						break;
					end;
				end;
			end;
			if( self:GetAllowedTeam( teamName ) ) then
				if( clients[teamName] == nil ) then
					clients[teamName] = {};
				end;
				table.insert( clients[teamName], ent );
			end;
		end;
	end;
	for teamName,team in pairs( clients ) do
		local count = #team;
		if( count > maxCount ) then
			maxCount = count;
			majorityTeam = teamName;
		elseif( count == maxCount ) then
			majorityTeam = nil;
			maxCount = count;
		end;
	end;
	local team = clients[majorityTeam] or {};
	local majorityTeam = majorityTeam or "N/A";
	return {
		name = majorityTeam,
		team = team
	};
end;