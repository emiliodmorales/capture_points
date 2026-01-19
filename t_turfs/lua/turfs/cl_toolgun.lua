--[[
	Custom toolgun panels
]]--

local PANEL = {};

function PANEL:Init()
	local parent = self:GetParent();
	self:SetSize( parent:GetWide(), parent:GetTall() );
	self.Container = vgui.Create( "flatUI_Container", self );
	self.ColorMixer = self.Container:Add( "DColorMixer" );
	self.ColorMixer:SetWangs( false );
	self.ColorMixer:SetPalette( false );
end;

function PANEL:PerformLayout( w, h )
	self.Container:SetSize( w, h );
	self.Container:SizeToContents();
	self.Container:Center();
end;

vgui.Register( "Turf_RadiusColor", PANEL, "DPanel" );