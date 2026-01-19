AddCSLuaFile( "cl_init.lua" )
AddCSLuaFile( "shared.lua" );
include( "shared.lua" );


function ENT:Initialize()
	self.NextTick = CurTime() + 1;
	self.AllowedTeams = {};
	self:SetModel( "models/hunter/plates/plate1x1.mdl" );
	self:PhysicsInit( SOLID_VPHYSICS );
	self:SetMoveType( MOVETYPE_VPHYSICS );
	self:SetSolid( SOLID_VPHYSICS );
	self:SetCollisionGroup( COLLISION_GROUP_DEBRIS );
	local phys = self:GetPhysicsObject();
	if( phys:IsValid() ) then
		phys:EnableMotion( false );
	end;
	self:SetCaptured( false );
	self:SetTeamID( 0 );
	self:SetPercentage( 0 );
	self:SetTeam( "N/A" );
	self:SetName( "N/A" );
	self:SetRadius( 300 );
	self:SetRadiusColor( Color( 20, 20, 20 ) );
	for id,name in pairs( Turf:GetDarkRPCategories() ) do
		self:SetAllowedTeam( name, true );
		self:SetNetworkedBool( "Allowed_Team_" .. name, true );
	end;
	self:CPPISetOwner( Entity( 1 ) );
end;

function ENT:Think()
	if( self.NextTick <= CurTime() ) then
		self.NextTick = CurTime() + 1;

		local teamTab = self:GetMajorityTeam();
		local clients = teamTab.team;
		local captured = self:GetCaptured();
		local percent = self:GetPercentage();
		local add = math.Round( ( 100 * 1 ) / T_FACTIONS.TurfConfig.CaptureTime );
		local teamID = self:GetTeamID();
		if( #clients > 0 ) then
			if( percent < 100 ) then
				if( teamTab.name ~= self:GetTeam() ) then
				
					
					if( percent + add < 100 ) then
						self:SetPercentage( percent + add );
						local client = clients[1];
						if( client:IsValid() ) then
							self:SetCapturingTeam( client:Team() );
						end;
					else

						self:SetPercentage( 100 );
						self:SetCaptured( true );
						self:SetTeam( teamTab.name );
						self:SetTeamID( clients[1]:Team() );
						for _,client in pairs( clients ) do

							client:addMoney( T_FACTIONS.TurfConfig.CaptureReward );
							if client.addXP then
								client:addXP(T_FACTIONS.TurfConfig.CaptureXPReward)
							end

							DarkRP.notify( client, 1, 3, "You have been rewarded $"
								..tostring(T_FACTIONS.TurfConfig.CaptureReward).." and "
								..tostring(T_FACTIONS.TurfConfig.CaptureXPReward).." experience!" );
								
						end;

						-- Send message to all players that the checkpoint has been captured
						do
							local ColorCheck
							if teamTab.name == "Light Side" then
								ColorCheck = 'Color( 0, 150, 255 )'
							elseif teamTab.name == "Dark Side" then
								ColorCheck = 'Color( 200, 0, 0 )'
							end
							MsgAll( Color( 167, 66, 245 ), "[CN] ", Color( 167, 66, 245 ), tostring( self:GetTurfName() ) .. " ", ColorCheck, tostring( teamTab.name ) )
						end

					end;
				else
					if( percent ~= 100 ) then
						self:SetPercentage( 100 );
					end;
				end;
			elseif( percent == 100 ) then
				if( teamTab.name == self:GetTeam() ) then

				else
					self:SetPercentage( 0 );
				end;
			end;
		else
			if( !captured ) then
				if( percent > 0 ) then
					self:SetPercentage( percent - add );
				end;
			end;
		end;

	end;
end;