--[[
	cl_init.lua
	--Halos around the people who aren't on your team that are in a turf
]]--
Turf = {};
include( "sh_init.lua" );

function Turf:OnLoad()
	--RunConsoleCommand( "spawnmenu_reload" );
end;

function Turf:Circle( x, y, rad )
	local circle = {};
	local tmp = 0;
	local qual = 50;
	for i=1,qual do
		tmp = math.rad( i * 360 ) / qual;
		circle[i] = { x = x + math.cos( tmp ) * rad, y = y + math.sin( tmp ) * rad };
	end;
	return circle;
end;

function Turf:DrawInfo( point )
	local data = self:GetData( point );
	local pos = point:GetPos();
	local dist = LocalPlayer():GetPos():Distance( pos );
	if( dist <= self.Config.FadeDistance or !LocalPlayer():Alive() and point:GetTeamID() == LocalPlayer():Team() ) then
		local alpha = 255 - ( 255 / self.Config.FadeDistance * dist );
		if( !LocalPlayer():Alive() and point:GetTeamID() == LocalPlayer():Team() ) then
			alpha = 150;
		end;
		local scrPos = ( pos + Vector( 0, 0, 20 ) ):ToScreen();
		local padding = 10;
		if( point.Size == nil ) then
			point.Size = 10;
		end;

		--If the point.Size < name width then increase it
		surface.SetFont( "flatUI TitleText fine" );
		local nameW, nameH = surface.GetTextSize( data.name );
		point.Size = math.Max( point.Size, ( nameW + padding ) );

		--Draw nametags
		--Based on the amount of people
		--If the total nameplate height is greater than the box size
		--Increase the box size
		local clients = point:GetClients();
		local count = #clients;
		if( count > 0 ) then
			count = count + 1;
			local namePlateH = 22;
			local totalH = count * namePlateH;
			for key,client in pairs( clients ) do
				local teamColor = team.GetColor( client:Team() );
				teamColor.a = alpha;
				surface.SetFont( "flatUI ButtonText tiny" );
				local nickW, nickH = surface.GetTextSize( client:Nick() );
				
				point.Size = math.Max( point.Size, totalH + ( nameH + 4 ), nickW + 8 );
				
				local posX = scrPos.x - point.Size / 2;
				local posY = scrPos.y + ( key - 1 ) * namePlateH - point.Size + ( nameH + 4 );

				surface.SetDrawColor( teamColor );
				surface.DrawRect( posX, posY, point.Size, namePlateH );

				surface.SetTextColor( Color( 255, 255, 255, alpha ) );
				surface.SetTextPos( posX + point.Size / 2 - nickW / 2, posY + 11 - nameH / 2 );
				surface.DrawText( client:Nick() );
			end;
		end;
		surface.SetDrawColor( Color( 150, 150, 150, alpha ) );
		surface.DrawOutlinedRect( scrPos.x - point.Size / 2, scrPos.y - point.Size, point.Size, point.Size );
		surface.DrawRect( scrPos.x - point.Size / 2, scrPos.y - point.Size, point.Size, nameH + 4 );

		draw.SimpleTextOutlined( data.name, "flatUI TitleText fine", scrPos.x, scrPos.y - point.Size + nameH / 2, Color( 255, 255, 255, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alpha ) );
	end;
end;



function Turf:DrawTurfOutline( point )
	local pos = point:GetPos();
	local dist = LocalPlayer():GetPos():Distance( pos );
	if( dist <= self.Config.FadeDistance or !LocalPlayer():Alive() and point:GetTeamID() == LocalPlayer():Team() ) then
		local alpha = 255 - ( 255 / self.Config.FadeDistance * dist );
		if( !LocalPlayer():Alive() and point:GetTeamID() == LocalPlayer():Team() ) then
			alpha = 150;
		end;
		local ang = point:GetAngles();
		local radius = point:GetRadius();
		local clients = point:GetClients();
		cam.Start3D2D( pos + ang:Up() * 2, ang, 1.0 );
			local circle = self:Circle( 0, 0, radius );
			local col = point:GetRadiusColor();
			col.a = alpha;
			surface.SetDrawColor( col );
			draw.NoTexture();
			surface.DrawPoly( circle );
			if( #clients > 0 ) then
				surface.DrawCircle( 0, 0, radius + 2, Color( 255, 255, 255 ) );
			end;
		cam.End3D2D();
	end;
end;



function Turf:DrawCaptured( point )
	local pos = point:GetPos();
	local dist = LocalPlayer():GetPos():Distance( pos );
	if( dist <= self.Config.FadeDistance or !LocalPlayer():Alive() and point:GetTeamID() == LocalPlayer():Team() ) then
		local captured = point:GetCaptured();
		if( captured ) then
			local scrPos = ( pos + Vector( 0, 0, 20 ) ):ToScreen();
			local alpha = 255 - ( 255 / self.Config.FadeDistance * dist );
			local teamID = point:GetTeamID();
			local text = point:GetTeam();
			local color = team.GetColor( teamID );

			if( !LocalPlayer():Alive() and teamID == LocalPlayer():Team() ) then
				alpha = 150;
			end;

			surface.SetFont( "flatUI TitleText fine" );
			local nameW, nameH = surface.GetTextSize( text );
			point.Size = math.max( point.Size, nameW + 4 );

			color.a = alpha;
			local xPos = scrPos.x - point.Size / 2;
			local padding = 10;
			local barWidth = point.Size;
			surface.SetDrawColor( Color( 150, 150, 150, alpha ) );
			surface.DrawRect( xPos, scrPos.y - 23, point.Size, 22 );
			
			draw.SimpleTextOutlined( text, "flatUI TitleText fine", xPos + point.Size / 2, scrPos.y - 11, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alpha ) );
		end;
	end;
end;



function Turf:DrawPercentage( point )
	local pos = point:GetPos();
	local dist = LocalPlayer():GetPos():Distance( pos );
	if( dist <= self.Config.FadeDistance or !LocalPlayer():Alive() and point:GetTeamID() == LocalPlayer():Team() ) then
		local alpha = 255 - ( 255 / self.Config.FadeDistance * dist );
		local percent = point:GetPercentage();
		if( percent < 100 and percent ~= 0 ) then
			local scrPos = ( pos + Vector( 0, 0, 20 ) ):ToScreen();
			local xPos = scrPos.x - point.Size / 2;
			local padding = 10;
			local barWidth = point.Size / 100 * percent - 2;
			local teamID = point:GetCapturingTeam();
			local teamColor = team.GetColor( LocalPlayer():Team() );
			if( teamID ~= 0 ) then
				teamColor = team.GetColor( teamID );
			end;
			teamColor.a = alpha
			surface.SetDrawColor( Color( 150, 150, 150, alpha ) );
			surface.DrawRect( xPos, scrPos.y - 23, point.Size, 22 );

			surface.SetDrawColor( teamColor );
			surface.DrawRect( xPos + 1, scrPos.y - 10, barWidth, 8 );
			
			surface.SetFont( "flatUI ButtonText mini" );
			local percentW, percentH = surface.GetTextSize( percent );
			surface.SetTextColor( Color( 255, 255, 255, alpha ) );
			surface.SetTextPos( xPos + barWidth - percentW / 2, scrPos.y - 12 );
			surface.DrawText( percent );

			surface.SetDrawColor( Color( 0, 0, 0, alpha ) );
			surface.DrawOutlinedRect( xPos + 1, scrPos.y - 11, point.Size - 2, 10 );
		end;
	end;
end;

function Turf:DrawRespawnTime()
	if( !LocalPlayer():Alive() ) then
		local time = LocalPlayer().DeathTimer;
		if( time ) then
			local diff = math.ceil( time - CurTime() );
			if( diff > 0 ) then
				local pos = {
					x = ScrW() / 2,
					y = ScrH() / 2 + 10
				};
				draw.SimpleTextOutlined( "Spawning:", "flatUI TitleText large", pos.x, pos.y - 30, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) );
				draw.SimpleTextOutlined( diff, "flatUI TitleText massive", pos.x, pos.y, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) );
				
			else
				LocalPlayer().DeathTimer = nil;
			end;
		end;
	end;
end;

/*
	HOOKS:
*/
function Turf.Hooks:HUDPaint()
	for _,point in pairs( ents.FindByClass( "turf_point" ) ) do
		self:DrawInfo( point );
		self:DrawCaptured( point );
		self:DrawPercentage( point );
	end;
	self:DrawRespawnTime();
end;

function Turf.Hooks:PostDrawOpaqueRenderables()
	for _,point in pairs( ents.FindByClass( "turf_point" ) ) do
		self:DrawTurfOutline( point );
	end;
end;

/*
	Nets:
*/
function Turf.Nets:DeathTimer()
	LocalPlayer().DeathTimer = CurTime() + Turf.Config.RespawnTime;
end;

function Turf.Nets:ReceiveSpectate()

end;