if SERVER then AddCSLuaFile() end
--[[ Tool Related Settings ]]--
TOOL.Category = "CN: Capture Points";
TOOL.Name = "#Turf Editor";

TOOL.ClientConVar["Turf_Name"] = "N/A";
TOOL.ClientConVar["Turf_Radius"] = "300";
TOOL.ClientConVar["Turf_Color_R"] = "20";
TOOL.ClientConVar["Turf_Color_G"] = "20";
TOOL.ClientConVar["Turf_Color_B"] = "20";
TOOL.ClientConVar["Turf_Draw_Plate"] = "0";
for id,name in pairs( Turf:GetDarkRPCategories() ) do
	TOOL.ClientConVar["Turf_Allowed_Team_" .. id] = "1";
end;
if (CLIENT) then
	


	language.Add("Tool.turf_editor.name", "Turf Editor")
	language.Add("Tool.turf_editor.desc", "Places and removes new turfs")
	language.Add("Tool.turf_editor.0", "Left click somewhere to place a turf, Right click to remove a turf.")
	
	function TOOL:BuildCPanel()
		local leftPadding = 15;
		local vertPadding = 10;
		local parent = self:GetParent();
		local textEntry = self:TextEntry( "Turf Name", "turf_editor_Turf_Name" );
		local radius = self:NumSlider( "Turf Radius", "turf_editor_Turf_Radius", 10, 800, 0 );
		radius:SetValue( 10 );
		
		self:AddControl( "CheckBox", {
			Label = "Draw Plate:",
			Description = "Should we draw the Turf Plate?",
			Command = "turf_editor_Turf_Draw_Plate"
		} );

		local radColor = self:AddControl( "Color", { Label = "Turf Color", Red = "turf_editor_Turf_Color_R", Green = "turf_editor_Turf_Color_G", Blue = "turf_editor_Turf_Color_B", Alpha = "colour_a" } )
		local radX, radY = radColor:GetPos();

		self:AddControl( "Label", {
			Text = "Allowed Teams:",
			Description = "List of teams allowed to use this Turf."
		} );
		local teams = Turf:GetTeams();
		for id,name in pairs( teams ) do
			self:AddControl( "CheckBox", {
				Label = name,
				Description = name,
				Command = "turf_editor_Turf_Allowed_Team_" .. id
			} );
		end;

		--Add payout rate for capturing it
	end

	function TOOL:RefreshList()
		local cPanel = GetControlPanel( "turf_editor" );
		cPanel:ClearControls();
		TOOL.BuildCPanel( cPanel );
	end;
	
	return
end

local function saveTurfs()

end;

local function placeTurf( pos )
	local turf = ents.Create( "Turf_Point" );
	turf:SetPos( pos );
	turf:SetAngles( Angle( 0, 0, 0 ) );
	turf:Spawn();
	if( turf.CPPISetOwner ) then
		turf:CPPISetOwner( Entity( 0 ) );
	end;
	local phys = turf:GetPhysicsObject();
	if( phys:IsValid() ) then
		phys:EnableMotion( false );
	end;
	return turf;
end;

function TOOL:DrawHUD()

end;

function TOOL:LeftClick( trace )
	if( SERVER ) then
		--Update the current turf if there is one under the trace
		if( !Turf or !Turf.SaveTurfs ) then
			return;
		end;
		local pos = trace.HitPos;
		local turf = trace.Entity;
		if( turf == nil or turf and turf:GetClass() ~= "turf_point" ) then
			turf = placeTurf( pos );
			DarkRP.notify( self:GetOwner(), 1, 3, "Turfs Saved!" );
		else
			DarkRP.notify( self:GetOwner(), 1, 3, "Turf Updated!" );
		end;
		local name = self:GetClientInfo( "Turf_Name" );
		local radius = self:GetClientNumber( "Turf_Radius" );
		local drawPlate = self:GetClientNumber( "Turf_Draw_Plate" );
		turf:SetTurfName( name );
		turf:SetRadius( radius );
		for id,name in pairs( Turf:GetTeams() ) do
			local var = self:GetClientNumber( "Turf_Allowed_Team_" .. id );
			if( var == 1 ) then
				var = true;
			else
				var = false;
			end;
			turf:SetAllowedTeam( name, var );
		end;
		local r = self:GetClientNumber( "Turf_Color_R" );
		local g = self:GetClientNumber( "Turf_Color_G" );
		local b = self:GetClientNumber( "Turf_Color_B" );
		turf:SetRadiusColor( Color( r, g, b ) );

		if( drawPlate == 0 ) then
			turf:SetRenderMode( 1 );
			turf:SetColor( Color( 255, 255, 255, 0 ) );
		else
			turf:SetRenderMode( 0 );
			turf:SetColor( Color( 255, 255, 255, 255 ) );
		end;

		undo.Create( "Turf Point" );
			undo.SetPlayer( self:GetOwner() );
			undo.AddEntity( turf );
			undo.AddFunction( function()
				Turf:SaveTurfs();
			end );
		undo.Finish();
		Turf:SaveTurfs();
	end;
end

function TOOL:RightClick(tr)
	local ent = tr.Entity
	local ply = self:GetOwner()
	if IsValid(ent) then
		if( ent:GetClass() == "turf_point" ) then
			if( !Turf or !Turf.SaveTurfs ) then
				return;
			end;
			DarkRP.notify( self:GetOwner(), 1, 3, "Turfs Saved!" );
			ent:Remove();
			Turf:SaveTurfs();
		end;
	end
end

function TOOL:Reload( trace )
	--Make it copy the current turf;
end;
