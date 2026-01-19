include( "shared.lua" )

function ENT:Draw()
    self:DrawModel()
    local pos = self:GetPos()
    local ang = self:GetAngles()
    ang:RotateAroundAxis( ang:Up(), 90 )
    ang:RotateAroundAxis( ang:Forward(), 90 )
    ang.y = LocalPlayer():EyeAngles().y - 90

    pos = pos + self:GetUp() * 15
    if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) < 250 * 250 then
        cam.Start3D2D( pos, ang, .15 )
            draw.RoundedBox( 5, - 200, - 285, 400, 20, Color( 80, 80, 80, 230 ) )
            draw.RoundedBox( 5, -200 + 2, - 285 + 2, math.Clamp( self:GetPercent() - 4, 0, 100 ) * 4.1, 20 - 4, Color( 0, 100, 255, 230 ) )
        cam.End3D2D()
    end
end