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
T_FACTIONS.ConquestConfig = T_FACTIONS.ConquestConfig || {}

if SERVER then return end

local FlashColor = Color( 167, 66, 245, 255 )

net.Receive( "T_FACTIONS.ConqInvite", function( len, ply )
	point = net.ReadString()
	ConquestCalled()
end )

net.Receive( "T_FACTIONS.Conquesters", function()
	if IsValid( T_FACTIONS.ConqFrame ) then
		T_FACTIONS.ConqFrame:Close()
	end
	hook.Add( "HUDPaint", "T_FACTIONS.DisplayConqBox", function()
		if GetGlobalString( "T_FACTIONS.ConquestPhase" ) == "Phase One" then
			status = "Attackers"
		else
			status = "Defenders"
		end
		int = GetGlobalInt( "T_FACTIONS.ConquestTimer" )
		TimeLeft = math.floor( int / 60 )
		SecondsLeft = ( int ) % 60
		ExactTime = string.format( "%02d:%02d", TimeLeft, SecondsLeft )
		draw.RoundedBox( 5, ScrW() - 176, ScrH() / 2 - 101, 152, 202, color_white )
		draw.RoundedBox( 5, ScrW() - 175, ScrH() / 2 - 100, 150, 200, Color( 20, 20, 20, 255 ) )
		draw.SimpleText( "CONQUEST", "DFontV1", ScrW() - 100, ScrH() / 2 - 95, color_white, TEXT_ALIGN_CENTER )
		draw.SimpleText( "_____________", "DFontV1", ScrW() - 100, ScrH() / 2 - 90, color_white, TEXT_ALIGN_CENTER )
		draw.SimpleText( "HOST", "DFontV1", ScrW() - 100, ScrH() / 2 - 65, color_white, TEXT_ALIGN_CENTER )
		draw.SimpleText( GetGlobalString( "T_FACTIONS.ConquestHost" ), "DFontV1", ScrW() - 100, ScrH() / 2 - 45, color_white, TEXT_ALIGN_CENTER )
		draw.SimpleText( "LOCATION", "DFontV1", ScrW() - 100, ScrH() / 2 - 10, color_white, TEXT_ALIGN_CENTER )
		draw.SimpleText( point, "DFontV1", ScrW() - 100, ScrH() / 2 + 10, color_white, TEXT_ALIGN_CENTER )
		draw.SimpleText( "_____________", "DFontV1", ScrW() - 100, ScrH() / 2 + 20, color_white, TEXT_ALIGN_CENTER )
		draw.SimpleText( status .. " Left: " .. GetGlobalInt( "T_FACTIONS.ConquestPlayers" ), "DFontV1", ScrW() - 100, ScrH() / 2 + 50, color_white, TEXT_ALIGN_CENTER )
		draw.SimpleText( "Time Left: " .. ExactTime, "DFontV1", ScrW() - 100, ScrH() / 2 + 75, color_white, TEXT_ALIGN_CENTER )
	end )
end )

net.Receive( "T_FACTIONS.FactConqEnd", function() 
	hook.Remove( "HUDPaint", "T_FACTIONS.DisplayConqBox" )
	SetGlobalBool( "T_FACTIONS.ConquestActive", false )
end )

function ConquestCalled()
	T_FACTIONS.ConqFrame = TDLib( "DFrame" )
	T_FACTIONS.ConqFrame:SetSize( 500, 350 )
	T_FACTIONS.ConqFrame:Center()
	T_FACTIONS.ConqFrame:MakePopup()
	T_FACTIONS.ConqFrame:SetTitle( "" )
	T_FACTIONS.ConqFrame:SetDraggable( false )
	T_FACTIONS.ConqFrame:ShowCloseButton( false )
	T_FACTIONS.ConqFrame:ClearPaint()
		:Background( Color( 0, 0, 0, 245 ) )
		:Text( "Participate in the conquest?", "CFontV1", Color( 255, 255, 255, 200 ), TEXT_ALIGN_CENTER, 0, - 20 )

	T_FACTIONS.ConqPulse = TDLib( "DPanel", T_FACTIONS.ConqFrame )
	T_FACTIONS.ConqPulse:SetPos( 0, 0 )
	T_FACTIONS.ConqPulse:SetPaintBackground( false )
	T_FACTIONS.ConqPulse:SetSize( T_FACTIONS.ConqFrame:GetSize() )
	T_FACTIONS.ConqPulse:SetBackgroundColor( Color( 120, 120, 120, 0 ) )
	T_FACTIONS.ConqPulse:On( "Paint", function( self, w, h )
		ConqPulsePanels( self )
	end )

	T_FACTIONS.ConqClose = TDLib( "DButton", T_FACTIONS.ConqPulse )
	T_FACTIONS.ConqClose:SetSize( 100, 30 )
	T_FACTIONS.ConqClose:SetPos( T_FACTIONS.ConqFrame:GetWide() * .78, 8 )
	T_FACTIONS.ConqClose:ClearPaint()
		:Background( Color( 255, 255, 255, 15 ) )
		:FadeHover( Color( 255, 0, 0, 180 ), 4.5 )
		:Text( "Exit Menu", "DFontV1" )
	T_FACTIONS.ConqClose:On( "DoClick", function( self ) 
		T_FACTIONS.ConqFrame:Close()
	end )

	T_FACTIONS.ConqTitle = TDLib( "DPanel", T_FACTIONS.ConqFrame )
	T_FACTIONS.ConqTitle:SetSize( T_FACTIONS.ConqFrame:GetWide() - 15, 70 )
	T_FACTIONS.ConqTitle:SetPos( 8, 40 )
	T_FACTIONS.ConqTitle:ClearPaint()
		:Background( Color( 255, 255, 255, 15 ) )
		:Text( "Conquest Called!", "AFontV1", Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, 0, - 15, true )
		:Text( "Target Point: " .. point, "CFontV1", Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, 0, 15, true )
	T_FACTIONS.ConqYes = TDLib( "DButton", T_FACTIONS.ConqPulse )
	T_FACTIONS.ConqYes:SetPos( T_FACTIONS.ConqPulse:GetWide() * .13, T_FACTIONS.ConqPulse:GetTall() * .6 )
	T_FACTIONS.ConqYes:SetPaintBackground( false )
	T_FACTIONS.ConqYes:SetSize( 150, 80 )
	T_FACTIONS.ConqYes:SetText( "" )
	T_FACTIONS.ConqYes:ClearPaint()
		:Background( Color( 70, 70, 70, 255 ) )
		:Text( "Yes", "CFontV1", Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER )
		:FadeHover( Color( 0, 200, 0, 180 ), 4.5 )
	T_FACTIONS.ConqYes:On( "DoClick", function( self ) 
		T_FACTIONS.ConqFrame:Close()
		SetGlobalInt( "T_FACTIONS.ConquestPlayers", GetGlobalInt( "T_FACTIONS.ConquestPlayers" ) + 1 )
		net.Start( "T_FACTIONS.AddToConquest" )
			net.WriteString( LocalPlayer():SteamID() )
		net.SendToServer()
		chat.AddText( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 0, 255, 0 ), "You have chosen to join the conquest with " .. ( GetGlobalInt( "T_FACTIONS.ConquestPlayers" ) - 1 ) .. " other defender(s)." )
	end )

	T_FACTIONS.ConqNo = TDLib( "DButton", T_FACTIONS.ConqPulse )
	T_FACTIONS.ConqNo:SetPos( T_FACTIONS.ConqPulse:GetWide() * .57, T_FACTIONS.ConqPulse:GetTall() * .6 )
	T_FACTIONS.ConqNo:SetPaintBackground( false )
	T_FACTIONS.ConqNo:SetSize( 150, 80 )
	T_FACTIONS.ConqNo:SetText( "" )
	T_FACTIONS.ConqNo:ClearPaint()
		:Background( Color( 70, 70, 70, 255 ) )
		:Text( "No", "CFontV1", Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER )
		:FadeHover( Color( 200, 0, 0, 180 ), 4.5 )
	T_FACTIONS.ConqNo:On( "DoClick", function( self ) 
		T_FACTIONS.ConqFrame:Close()
		chat.AddText( Color( 167, 66, 245 ), T_FACTIONS.ConquestConfig.Prefix .. " ", Color( 255, 255, 255 ), "You have chosen not to join the conquest." )
	end )
end

function ConqPulsePanels( pnl )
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