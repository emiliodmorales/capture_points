AddCSLuaFile( "cl_init.lua" )
AddCSLuaFile( "shared.lua" )
include( "shared.lua" )

function ENT:Initialize()
    self:SetModel( T_FACTIONS.HoloConfig.JediHolo )
    self:SetUseType( SIMPLE_USE )
    self:PhysicsInit( SOLID_NONE )
    self:SetMoveType( MOVETYPE_NONE )
    self:SetSolid( SOLID_VPHYSICS )
    local phys = self:GetPhysicsObject()
    if phys:IsValid() then
        phys:Wake()
    end
end

function ENT:Use( ply )
    if IsValid( ply ) && ply:IsPlayer() then
        if self:GetParent():GetNWBool( "should_have_jedi", true ) then
            return
        end
        self:Remove()
        ply:SetNWBool( "has_jedi_holo", true )
    end
end