include( "shared.lua" )

function ENT:Draw()

    self:DrawModel()
    local pos = self:GetPos()
    local ang = self:GetAngles()
    if self:GetActivator() != LocalPlayer() then return end
    ang:RotateAroundAxis( ang:Up(), 90 )
    ang:RotateAroundAxis( ang:Forward(), 90 )
    ang.y = LocalPlayer():EyeAngles().y - 90

    pos = pos + self:GetUp() * 15
    
    cam.Start3D2D( pos, ang, .15 )
        draw.RoundedBox( 5, -200, -125, 400, 20, Color( 0, 100, 100, 230 ) )
        draw.RoundedBox( 5, -200 + 2, -125 + 2, math.Clamp( self:GetPercent() -4, 0, 100 ) * 4.1, 20-4, Color( 0, 100, 255, 230 ) )
    cam.End3D2D()

end

local GlowyThing = {
    [0] = Color( 0, 0, 255 ),
    [1] = Color( 0, 255, 0 ),
    [2] = Color( 255, 120, 0 ),
    [4] = Color( 255, 255, 255 ),
    [5] = Color( 255, 255, 0 ),
}

hook.Add( "PreDrawHalos", "SetTheGlow", function() 

    local Glow = {}
	
    local function GetTheGlow( SetGlow )
        
		Glow[SetGlow] = Glow[SetGlow] or {}
		
        return Glow[SetGlow]
    
	end

    for k, v in pairs( ents.FindByClass( "vn_crystals" ) ) do
	
        table.insert( GetTheGlow( v:GetSkin() ), v )
		
    end

    for CheckSkin, SetColor in pairs( GlowyThing ) do
	
        halo.Add( GetTheGlow( CheckSkin ), SetColor, 10, 10, 2, true, false )
		
    end

end )