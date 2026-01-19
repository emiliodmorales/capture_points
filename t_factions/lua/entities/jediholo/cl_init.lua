include( "shared.lua" )

function ENT:Draw()
    self:DrawModel()
end

function ENT:Think()
    self:SetAngles( Angle( 0, CurTime() * 50, 0 ) )
end