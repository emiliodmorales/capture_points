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

if SERVER then return end

local FlashColor = Color( 167, 66, 245, 255 )

net.Receive( "T_FACTIONS.RaidInvite", function( len, ply )
	defenders = net.ReadString()
	RaidCalled()
end )

net.Receive( "T_FACTIONS.FactionRaiders", function( len, ply )
	local attackers = net.ReadString()
	local defend = net.ReadString()
	timer.Simple( 1, function()
		print( "ATTACKER STRING = " .. GetGlobalString( "T_FACTIONS.Attackers" ) )
		print( "DEFENDER STRING = " .. GetGlobalString( "T_FACTIONS.Defenders" ) )
		if IsValid( T_FACTIONS.MainFrame ) then
			T_FACTIONS.MainFrame:Close()
		end
		hook.Add( "HUDPaint", "T_FACTIONS.DisplayRaidBox", function()
			int = GetGlobalInt( "T_FACTIONS.FactRaidTimer" )
			TimeLeft = math.floor( int / 60 )
			SecondsLeft = ( int ) % 60
			ExactTime = string.format( "%02d:%02d", TimeLeft, SecondsLeft )
			draw.RoundedBox( 5, ScrW() - 176, ScrH() / 2 - 101, 152, 202, color_white )
			draw.RoundedBox( 5, ScrW() - 175, ScrH() / 2 - 100, 150, 200, Color( 20, 20, 20, 255 ) )
			draw.SimpleText( "RAID", "DFontV1", ScrW() - 100, ScrH() / 2 - 95, color_white, TEXT_ALIGN_CENTER )
			draw.SimpleText( "_____________", "DFontV1", ScrW() - 100, ScrH() / 2 - 90, color_white, TEXT_ALIGN_CENTER )
			draw.SimpleText( "ATTACKERS", "DFontV1", ScrW() - 100, ScrH() / 2 - 65, color_white, TEXT_ALIGN_CENTER )
			draw.SimpleText( GetGlobalString( "T_FACTIONS.Attackers" ), "DFontV1", ScrW() - 100, ScrH() / 2 - 45, color_white, TEXT_ALIGN_CENTER )
			draw.SimpleText( "DEFENDERS", "DFontV1", ScrW() - 100, ScrH() / 2 - 10, color_white, TEXT_ALIGN_CENTER )
			draw.SimpleText( GetGlobalString( "T_FACTIONS.Defenders" ), "DFontV1", ScrW() - 100, ScrH() / 2 + 10, color_white, TEXT_ALIGN_CENTER )
			draw.SimpleText( "_____________", "DFontV1", ScrW() - 100, ScrH() / 2 + 20, color_white, TEXT_ALIGN_CENTER )
			draw.SimpleText( "Attackers Left: " .. GetGlobalInt( "T_FACTIONS.ActiveRaiders" ), "DFontV1", ScrW() - 100, ScrH() / 2 + 50, color_white, TEXT_ALIGN_CENTER )
			draw.SimpleText( "Time Left: " .. ExactTime, "DFontV1", ScrW() - 100, ScrH() / 2 + 75, color_white, TEXT_ALIGN_CENTER )
		end )
	end )
end )

net.Receive( "T_FACTIONS.FactRaidEnd", function() 
	hook.Remove( "HUDPaint", "T_FACTIONS.DisplayRaidBox" )
	SetGlobalBool( "T_FACTIONS.RaidActive", false )
end )

function RaidCalled()
	T_FACTIONS.MainFrame = TDLib( "DFrame" )
	T_FACTIONS.MainFrame:SetSize( 500, 350 )
	T_FACTIONS.MainFrame:Center()
	T_FACTIONS.MainFrame:MakePopup()
	T_FACTIONS.MainFrame:SetTitle( "" )
	T_FACTIONS.MainFrame:SetDraggable( false )
	T_FACTIONS.MainFrame:ShowCloseButton( false )
	T_FACTIONS.MainFrame:ClearPaint()
		:Background( Color( 0, 0, 0, 245 ) )
		:Text( "Participate in the raid?", "CFontV1", Color( 255, 255, 255, 200 ), TEXT_ALIGN_CENTER, 0, - 20 )

	T_FACTIONS.PulsePanel = TDLib( "DPanel", T_FACTIONS.MainFrame )
	T_FACTIONS.PulsePanel:SetPos( 0, 0 )
	T_FACTIONS.PulsePanel:SetPaintBackground( false )
	T_FACTIONS.PulsePanel:SetSize( T_FACTIONS.MainFrame:GetSize() )
	T_FACTIONS.PulsePanel:SetBackgroundColor( Color( 120, 120, 120, 0 ) )
	T_FACTIONS.PulsePanel:On( "Paint", function( self, w, h )
		RaidPulsePanels( self )
	end )
--[[
	T_FACTIONS.MenuClose = TDLib( "DButton", T_FACTIONS.PulsePanel )
	T_FACTIONS.MenuClose:SetSize( 100, 30 )
	T_FACTIONS.MenuClose:SetPos( T_FACTIONS.MainFrame:GetWide() * .78, 8 )
	T_FACTIONS.MenuClose:ClearPaint()
		:Background( Color( 255, 255, 255, 15 ) )
		:FadeHover( Color( 255, 0, 0, 180 ), 4.5 )
		:Text( "Exit Menu", "DFontV1" )
	T_FACTIONS.MenuClose:On( "DoClick", function( self ) 
		T_FACTIONS.MainFrame:Close()
	end )
--]]
	T_FACTIONS.TitlePanel = TDLib( "DPanel", T_FACTIONS.MainFrame )
	T_FACTIONS.TitlePanel:SetSize( T_FACTIONS.MainFrame:GetWide() - 15, 70 )
	T_FACTIONS.TitlePanel:SetPos( 8, 40 )
	T_FACTIONS.TitlePanel:ClearPaint()
		:Background( Color( 255, 255, 255, 15 ) )
		:DualText(
			"Faction Raid Called!",
			"AFontV1",
			Color( 255, 255, 255, 200 ),
			"Target Faction: " .. defenders,
			"CFontV1",
			Color( 255, 255, 255, 255 ),
			TEXT_ALIGN_CENTER,
			2
		)

	T_FACTIONS.YesPanel = TDLib( "DButton", T_FACTIONS.PulsePanel )
	T_FACTIONS.YesPanel:SetPos( T_FACTIONS.PulsePanel:GetWide() * .13, T_FACTIONS.PulsePanel:GetTall() * .6 )
	T_FACTIONS.YesPanel:SetPaintBackground( false )
	T_FACTIONS.YesPanel:SetSize( 150, 80 )
	T_FACTIONS.YesPanel:SetText( "" )
	T_FACTIONS.YesPanel:ClearPaint()
		:Background( Color( 70, 70, 70, 255 ) )
		:Text( "Yes", "CFontV1", Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER )
		:FadeHover( Color( 0, 200, 0, 180 ), 4.5 )
	T_FACTIONS.YesPanel:On( "DoClick", function( self ) 
		T_FACTIONS.MainFrame:Close()
		SetGlobalInt( "T_FACTIONS.ActiveRaiders", GetGlobalInt( "T_FACTIONS.ActiveRaiders" ) + 1 )
		net.Start( "T_FACTIONS.AddToRaid" )
			net.WriteString( LocalPlayer():SteamID() )
		net.SendToServer()
		chat.AddText( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 0, 255, 0 ), "You have chosen to participate in the raid with " .. ( GetGlobalInt( "T_FACTIONS.ActiveRaiders" ) - 1 ) .. " other raider(s)." )
	end )

	T_FACTIONS.NoPanel = TDLib( "DButton", T_FACTIONS.PulsePanel )
	T_FACTIONS.NoPanel:SetPos( T_FACTIONS.PulsePanel:GetWide() * .57, T_FACTIONS.PulsePanel:GetTall() * .6 )
	T_FACTIONS.NoPanel:SetPaintBackground( false )
	T_FACTIONS.NoPanel:SetSize( 150, 80 )
	T_FACTIONS.NoPanel:SetText( "" )
	T_FACTIONS.NoPanel:ClearPaint()
		:Background( Color( 70, 70, 70, 255 ) )
		:Text( "No", "CFontV1", Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER )
		:FadeHover( Color( 200, 0, 0, 180 ), 4.5 )
	T_FACTIONS.NoPanel:On( "DoClick", function( self ) 
		T_FACTIONS.MainFrame:Close()
		chat.AddText( Color( 167, 66, 245 ), T_FACTIONS.RaidConfig.Prefix .. " ", Color( 255, 255, 255 ), "You have chosen not to participate in the raid." )
	end )
end

function RaidPulsePanels( pnl )
	if PulseIt then
		FlashColor.a = FlashColor.a - 100 * FrameTime()
	else
		FlashColor.a = FlashColor.a + 100 * FrameTime()
	end
			
	if FlashColor.a >= 200 then
		PulseIt = true
	elseif FlashColor.a <= 60 then
		PulseIt = false
	end
			
	FlashColor.a = math.Clamp( FlashColor.a, 60, 230 )
	surface.SetDrawColor( FlashColor )
	surface.DrawRect( 0, 0, pnl:GetWide(), 7 )
	surface.DrawRect( 0, 7, 7, pnl:GetTall() - 7 )
	surface.DrawRect( 0, pnl:GetTall() - 7, pnl:GetWide(), 7 )
	surface.DrawRect( pnl:GetWide() - 7, 7, 7, pnl:GetTall() - 14 )
end