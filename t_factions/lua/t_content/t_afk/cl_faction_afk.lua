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

surface.CreateFont( "AAFK_Font", {
	font = "Arial",
	size = 16,
	weight = 800,
} )


local function DrawToPlayerScreen()
	if not LocalPlayer():GetNWBool("TInactive", false) then return end
	local x, y = ScrW() / 2, ScrH() / 2 - 50
	surface.SetDrawColor( 0, 0, 0, 128 )
	surface.DrawRect( x - 64, y, 128, 30 )
	surface.DrawRect( x - 62, y + 2, 124, 26 )
	draw.SimpleTextOutlined( "YOU ARE AFK", "AAFK_Font", x, y + 8, Color( 255,0,0,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0,0,0,255) )
end

local function DrawOtherPlayersAFK( ply )
	if not ply:GetNWBool("TInactive", false) then return end

	local eyeang = EyeAngles()
	local pos = ply:GetPos() + Vector(2,0,75)
	local ang = Angle(0, eyeang.y, 90)

	ang:RotateAroundAxis(vector_up, -90)

	cam.Start3D2D( pos, ang, 0.2 )
		surface.SetDrawColor( 255, 0, 0, 60 )
		surface.DrawRect( -32, 0, 64, 16 )
		surface.SetFont( "AAFK_Font" )
		surface.SetTextColor( 0, 0, 0, 200 )
		surface.SetTextPos( -12, 0 )
		surface.DrawText( "AFK" )
	cam.End3D2D()
end


hook.Add( "HUDPaint", "AAFK_HUDPaint", function()
	DrawToPlayerScreen()
end)

hook.Add( "PostPlayerDraw", "AAFK_PlayerAFKDraw", function( ply )
	if ply == LocalPlayer() then return end
	DrawOtherPlayersAFK( ply )
end )