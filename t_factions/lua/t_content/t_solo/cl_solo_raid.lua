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

if SERVER then return end

local FlashColor = Color( 167, 66, 245, 255 )
local choice = ""

-- TODO
-- Do a little box that says "Back" on the model panel to take them back to player solo menu.

local function NLTxt( Txt, Pnl )
	local Count = 0
	Txt = Txt:gsub(".", function( CharCount )
		Count = Count + surface.GetTextSize( CharCount )
		if Count >= Pnl then
			Count = 0
			return "\n" .. CharCount
		end
		return CharCount
	end)

	return Txt, Count
end

local function WrapIt( Txt, Pnl, FData )
	local Count = 0

	surface.SetFont( FData )

	local TxtSize = surface.GetTextSize( " " )
	Txt = Txt:gsub( "(%s?[%S]+)", function( GetTxt )
		local CharCount = string.sub( GetTxt, 1, 1 )
		if CharCount == "\n" or CharCount == "\t" then
			Count = 0
		end

		local WordLength = surface.GetTextSize( GetTxt )
		Count = Count + WordLength

		if WordLength >= Pnl then
			local splitWord, splitPoint = NLTxt( GetTxt, Pnl )
			Count = splitPoint
			return splitWord
		elseif Count < Pnl then
			return GetTxt
		end

		if CharCount == " " then
			Count = WordLength - TxtSize
			return "\n" .. string.sub( GetTxt, 2 )
		end

		Count = WordLength
		return "\n" .. GetTxt
	end )

	return Txt
end

local anims = {
	"pose_standing_01",
	"pose_standing_02",
	"pose_standing_03",
	"pose_standing_04",
	"walk_magic",
}

net.Receive( "T_FACTIONS.FactionSolo", function( len, ply )
	JTable = net.ReadTable()
	hook.Remove( "HUDPaint", "T_FACTIONS.DrawSolo" )
	SoloMenu()
end )

function SoloMenu()
	T_FACTIONS.SoloFrame = TDLib( "DFrame" )
	T_FACTIONS.SoloFrame:SetSize( ScrW() * .5, 500 )
	T_FACTIONS.SoloFrame:Center()
	T_FACTIONS.SoloFrame:MakePopup()
	T_FACTIONS.SoloFrame:SetTitle( "" )
	T_FACTIONS.SoloFrame:SetDraggable( false )
	T_FACTIONS.SoloFrame:ShowCloseButton( false )
	T_FACTIONS.SoloFrame:ClearPaint()
		:Background( Color( 0, 0, 0, 245 ) )

	T_FACTIONS.SoloPulse = TDLib( "DPanel", T_FACTIONS.SoloFrame )
	T_FACTIONS.SoloPulse:SetPos( 0, 0 )
	T_FACTIONS.SoloPulse:SetPaintBackground( false )
	T_FACTIONS.SoloPulse:SetSize( T_FACTIONS.SoloFrame:GetSize() )
	T_FACTIONS.SoloPulse:SetBackgroundColor( Color( 120, 120, 120, 0 ) )
	T_FACTIONS.SoloPulse:On( "Paint", function( self, w, h )
		SoloPulsePanels( self )
	end )

	T_FACTIONS.SoloClose = TDLib( "DButton", T_FACTIONS.SoloPulse )
	T_FACTIONS.SoloClose:SetSize( 100, 30 )
	T_FACTIONS.SoloClose:SetPos( 10, 8 )
	T_FACTIONS.SoloClose:ClearPaint()
		:Background( Color( 255, 255, 255, 15 ) )
		:FadeHover( Color( 255, 0, 0, 180 ), 4.5 )
		:Text( "Exit Menu", "DFontV1" )
	T_FACTIONS.SoloClose:On( "DoClick", function( self ) 
		T_FACTIONS.SoloFrame:Close()
	end )

	T_FACTIONS.SoloTitle = TDLib( "DPanel", T_FACTIONS.SoloFrame )
	T_FACTIONS.SoloTitle:SetSize( T_FACTIONS.SoloFrame:GetWide() - 17, 70 )
	T_FACTIONS.SoloTitle:SetPos( 8, 40 )
	T_FACTIONS.SoloTitle:ClearPaint()
		:Background( Color( 255, 255, 255, 15 ) )
		:DualText(
			"Solo Raid!",
			"AFontV1",
			Color( 255, 255, 255, 200 ),
			"Choose your target!",
			"CFontV1",
			Color( 255, 255, 255, 255 ),
			TEXT_ALIGN_CENTER,
			2
		)

	T_FACTIONS.SoloBack = TDLib( "DPanel", T_FACTIONS.SoloFrame )
	T_FACTIONS.SoloBack:SetSize( T_FACTIONS.SoloFrame:GetWide() - 120, T_FACTIONS.SoloFrame:GetTall() * .65 )
	T_FACTIONS.SoloBack:SetPos( T_FACTIONS.SoloFrame:GetWide() * .07 - 2, T_FACTIONS.SoloFrame:GetTall() * .25 )
	T_FACTIONS.SoloBack:ClearPaint()
		:Background( Color( 10, 10, 10, 200 ) )

	T_FACTIONS.SoloScroll = TDLib( "DScrollPanel", T_FACTIONS.SoloBack )
	T_FACTIONS.SoloScroll:Dock( FILL )
	print( "Scroll panel actually works." )
	for k, v in pairs( T_FACTIONS.SoloConfig.SoloJobs ) do 
		for _, ply in pairs( player.GetAll() ) do
			if table.IsEmpty( JTable ) then
				T_FACTIONS.SoloBack:ClearPaint()
					:Background( Color( 10, 10, 10, 200 ) )
					:Text( "No players available for you to raid.", "CFontV1" )
				return
			end
			if ply:getJobTable().name == v.name then
				if ply:getJobTable().faction == LocalPlayer():getJobTable().faction then continue end
				T_FACTIONS.ScrollButt = TDLib( "DButton", T_FACTIONS.SoloScroll )
				T_FACTIONS.ScrollButt:SetText( "" )
				T_FACTIONS.ScrollButt:DockMargin( 0, 0, 0, T_FACTIONS.SoloBack:GetTall() * .02 )
				T_FACTIONS.ScrollButt:Dock( TOP )
				T_FACTIONS.ScrollButt:SetTall( T_FACTIONS.SoloBack:GetTall() * .22 + 6 )
				T_FACTIONS.ScrollButt:ClearPaint()
					:Background( Color( 50, 50, 50 ) )
					:FadeHover( Color( 167, 66, 245, 100 ), 4.5 )
					:Outline( Color( 167, 66, 245, 100 ), 2 )
					:Text( ply:getJobTable().name, "DFontV1", Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, 0, 0, true )
					:Text( ply:Nick(), "DFontV1", Color( 255, 255, 255 ), TEXT_ALIGN_LEFT, 15, 0, true )
					:Text( "Rewards", "DFontV1", Color( 255, 255, 255 ), TEXT_ALIGN_RIGHT, - 50, - 25, true )
					:Text( v.xp .. " Exp", "DFontV1", Color( 255, 255, 255 ), TEXT_ALIGN_RIGHT, - 50, - 5, true )
					:Text( "$" .. v.credits, "DFontV1", Color( 255, 255, 255 ), TEXT_ALIGN_RIGHT, - 60, 15, true )
				T_FACTIONS.ScrollButt:On( "DoClick", function( self ) 
					chat.AddText( Color( 167, 66, 245 ), T_FACTIONS.SoloConfig.Prefix .. " ", Color( 255, 255, 255 ), "You are now viewing ", ply:getJobTable().color, ply:getJobTable().name )
					T_FACTIONS.SoloFrame:Hide()
					T_FACTIONS.ModelFrame = TDLib( "DFrame" )
					T_FACTIONS.ModelFrame:SetSize( ScrW() * .2, 500 )
					T_FACTIONS.ModelFrame:Center()
					T_FACTIONS.ModelFrame:MakePopup()
					T_FACTIONS.ModelFrame:SetTitle( "" )
					T_FACTIONS.ModelFrame:SetDraggable( false )
					T_FACTIONS.ModelFrame:ShowCloseButton( false )
					T_FACTIONS.ModelFrame:ClearPaint()
						:Background( Color( 0, 0, 0, 255 ) )
						:Outline( Color( 167, 66, 245, 100 ), 4 )
					T_FACTIONS.ModelBack = TDLib( "DPanel", T_FACTIONS.ModelFrame )
					T_FACTIONS.ModelBack:SetSize( T_FACTIONS.ModelFrame:GetWide() - 5, T_FACTIONS.ModelFrame:GetTall() / 2 )
					T_FACTIONS.ModelBack:SetPos( 2.5, 15 )
					T_FACTIONS.ModelBack:ClearPaint()
						:Background( Color( 50, 50, 50 ) )

					T_FACTIONS.ModelPanel = TDLib( "DModelPanel", T_FACTIONS.ModelBack )
					T_FACTIONS.ModelPanel:Dock( FILL )
					T_FACTIONS.ModelPanel:SetModel( ply:GetModel() )
					local mn, mx = T_FACTIONS.ModelPanel.Entity:GetRenderBounds()
					local size = 0
					size = math.max( size, math.abs( mn.x ) + math.abs( mx.x ) )
					size = math.max( size, math.abs( mn.y ) + math.abs( mx.y ) )
					size = math.max( size, math.abs( mn.z ) + math.abs( mx.z ) )
					T_FACTIONS.ModelPanel:SetCamPos( Vector( size, size, size + 10 ) )
					T_FACTIONS.ModelPanel:SetLookAt( ( mn + mx ) * 0.5 )

					local boneIndex = T_FACTIONS.ModelPanel.Entity:LookupBone( "ValveBiped.Bip01_Head1" )

					if boneIndex ~= nil then
						local headpos = T_FACTIONS.ModelPanel.Entity:GetBonePosition( boneIndex )
						T_FACTIONS.ModelPanel:SetLookAt( headpos-Vector(0, 0, 25) )
						T_FACTIONS.ModelPanel:SetCamPos( headpos-Vector( -75, -20, 0 ) )
					end
					rand = table.Random( anims )
					function T_FACTIONS.ModelPanel.Entity:GetPlayerColor()
						return Vector( 1, 0, 0 )
					end
					function T_FACTIONS.ModelPanel:LayoutEntity( ent )
						T_FACTIONS.ModelPanel:SetFOV( 70 + ( math.sin( RealTime() ) * 3.5 ) )
						ent:SetSequence( ent:LookupSequence( rand ) )
						T_FACTIONS.ModelPanel:RunAnimation()
					end
					T_FACTIONS.ModelDetails = TDLib( "DPanel", T_FACTIONS.ModelFrame )
					T_FACTIONS.ModelDetails:SetSize( T_FACTIONS.ModelFrame:GetWide() - 5, T_FACTIONS.ModelFrame:GetTall() / 2.5 )
					T_FACTIONS.ModelDetails:SetPos( 2.5, T_FACTIONS.ModelFrame:GetTall() * .57 )
					T_FACTIONS.ModelDetails:ClearPaint()
						:Background( Color( 50, 50, 50 ) )
						:Text( "JOB: " .. ply:getJobTable().name, "DFontV1", Color( 255, 255, 255 ), TEXT_ALIGN_LEFT, 15, -60, true )
						:Text( "NAME: " .. ply:Nick(), "DFontV1", Color( 255, 255, 255 ), TEXT_ALIGN_LEFT, 15, -35, true )
						:Text( "HEALTH: " .. ply:Health(), "DFontV1", Color( 255, 255, 255 ), TEXT_ALIGN_LEFT, 15, -10, true )
						:Text( "ARMOR: " .. ply:Armor(), "DFontV1", Color( 255, 255, 255 ), TEXT_ALIGN_LEFT, 15, 15, true )
					T_FACTIONS.SoloModelPulse = TDLib( "DPanel", T_FACTIONS.ModelFrame )
					T_FACTIONS.SoloModelPulse:SetPos( 0, 0 )
					T_FACTIONS.SoloModelPulse:SetPaintBackground( false )
					T_FACTIONS.SoloModelPulse:SetSize( T_FACTIONS.ModelFrame:GetSize() )
					T_FACTIONS.SoloModelPulse:SetBackgroundColor( Color( 120, 120, 120, 0 ) )
					T_FACTIONS.SoloModelPulse:On( "Paint", function( self, w, h )
						SoloPulsePanels( self )
					end )
					T_FACTIONS.ModelClose = TDLib( "DButton", T_FACTIONS.SoloModelPulse )
					T_FACTIONS.ModelClose:SetSize( 75, 30 )
					T_FACTIONS.ModelClose:SetPos( 8, 15 )
					T_FACTIONS.ModelClose:ClearPaint()
						:Background( Color( 255, 255, 255, 15 ) )
						:FadeHover( Color( 255, 0, 0, 180 ), 4.5 )
						:Text( "<<< Back", "DFontV1" )
					T_FACTIONS.ModelClose:On( "DoClick", function( self ) 
						T_FACTIONS.ModelFrame:Close()
						T_FACTIONS.SoloFrame:Show()
					end )
					T_FACTIONS.SoloRaid = TDLib( "DButton", T_FACTIONS.SoloModelPulse )
					T_FACTIONS.SoloRaid:SetSize( T_FACTIONS.SoloModelPulse:GetWide() - 50, 50 )
					T_FACTIONS.SoloRaid:SetPos( 25, T_FACTIONS.SoloModelPulse:GetTall() - 70 )
					T_FACTIONS.SoloRaid:SetText( "" )
					T_FACTIONS.SoloRaid:ClearPaint()
						:Background( Color( 255, 255, 255, 15 ) )
						:FadeHover( Color( 0, 200, 0, 180 ), 4.5 )
						:Text( "RAID", "CFontV1" )
					T_FACTIONS.SoloRaid:On( "DoClick", function( self )
						T_FACTIONS.ModelFrame:Close()
						chat.AddText( Color( 167, 66, 245, 100 ), T_FACTIONS.SoloConfig.Prefix .. " ", Color( 255, 255, 255 ), "Your solo raid target is ", Color( 167, 66, 245, 100 ), ply:Nick() )
						SetGlobalString( "T_FACTIONS.SoloAttacker", LocalPlayer():Nick() )
						SetGlobalString( "T_FACTIONS.SoloTarget", ply:Nick() )
						net.Start( "T_FACTIONS.SoloActive" )
							net.WriteString( GetGlobalString( "T_FACTIONS.SoloAttacker" ) )
							net.WriteString( GetGlobalString( "T_FACTIONS.SoloTarget" ) )
							net.WriteInt( v.credits, 32 )
							net.WriteInt( v.xp, 32 )
						net.SendToServer()
					end )
				end )
			end
		end
	end
end

net.Receive( "T_FACTIONS.BroadcastToAll", function() 
	SetGlobalBool( "T_FACTIONS.SoloRaidActive", true )
	StartSolo()
end )

function StartSolo()
	hook.Add( "HUDPaint", "T_FACTIONS.DrawSolo", function() 
		int = GetGlobalInt( "T_FACTIONS.SoloTimer" )
		TimeLeft = math.floor( int / 60 )
		SecondsLeft = ( int ) % 60
		ExactTime = string.format( "%02d:%02d", TimeLeft, SecondsLeft )
		draw.RoundedBox( 5, ScrW() - 176, ScrH() / 2 - 101, 152, 92, color_white )
		draw.RoundedBox( 5, ScrW() - 175, ScrH() / 2 - 100, 150, 90, Color( 20, 20, 20, 255 ) )
		draw.SimpleText( "SOLO RAID", "DFontV1", ScrW() - 100, ScrH() / 2 - 95, color_white, TEXT_ALIGN_CENTER )
		draw.SimpleText( "_____________", "DFontV1", ScrW() - 100, ScrH() / 2 - 90, color_white, TEXT_ALIGN_CENTER )
		draw.SimpleText( "TIME LEFT", "DFontV1", ScrW() - 100, ScrH() / 2 - 65, color_white, TEXT_ALIGN_CENTER )
		draw.SimpleText( ExactTime, "DFontV1", ScrW() - 100, ScrH() / 2 - 45, color_white, TEXT_ALIGN_CENTER )
	end )
end

net.Receive( "T_FACTIONS.SolORaidEnd", function() 
	hook.Remove( "HUDPaint", "T_FACTIONS.DrawSolo" )
	SetGlobalBool( "T_FACTIONS.SoloRaidActive", false )
end )

function SoloPulsePanels( pnl )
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