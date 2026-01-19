AddCSLuaFile( "cl_init.lua" )
AddCSLuaFile( "shared.lua" )
include("shared.lua")

-- NWBool( "hasholo" ) = Player has a holocron
-- NWBool( "should_have_sith" ) = Should deposit have a holocron


function ENT:Initialize()
    self:SetModel( "models/hunter/blocks/cube075x2x075.mdl" )
    self:SetMaterial( "models/props_foliage/tree_deciduous_01a_trunk" )
    self:PhysicsInit( SOLID_VPHYSICS )
    self:SetMoveType( MOVETYPE_FLY )
    self:SetSolid( SOLID_VPHYSICS )
    self:DropToFloor()
    self:SetPercent( 1 )
    self:SetNWBool( "should_have_sith", true )
    local phys = self:GetPhysicsObject()
    if phys:IsValid() then
        phys:Wake()
    end
    if self:GetNWBool( "should_have_sith", true ) then
        self.SpawnHolo = ents.Create( "sithholo" )
        self.SpawnHolo:PhysicsInit( SOLID_NONE )
        self.SpawnHolo:SetMoveType( MOVETYPE_NONE )
        self.SpawnHolo:SetParent( self.Entity )
        self.SpawnHolo:SetPos( self.SpawnHolo:GetParent():GetPos() + Vector( 0, 0, 30 ) )
        self.SpawnHolo:Spawn()
        self.SpawnHolo:Activate()
    end
end

function ENT:Use( ply )
	if ply:IsPlayer() then
        if ply:KeyDown( IN_USE ) then 
            if self:GetNWBool( "should_have_sith", true ) then
                if ply:getJobTable().faction == "Jedi Order" then
                    if T_FACTIONS.HoloConfig.RestrictedJobs[ply:getJobTable().name] then
                        return
                    end
                    if !GetGlobalBool( "T_FACTIONS.RaidActive", true ) then
                        return
                    end
                    self:SetPercent( math.Clamp( self:GetPercent() + 1, 0, 100 ) )
                    if self:GetPercent() >= 100 then
                        self.SpawnHolo:Remove()
                        self:SetNWBool( "should_have_sith", false )
                        ply:SetNWBool( "has_sith_holo", true )
                        MsgAll( Color( 167, 66, 245 ), "[T-FACTIONS] ", Color( 255, 255, 255 ), ply:Nick() .. " has taken the Sith Holocron!" )
                        self:SetPercent( 0 )
                    elseif ply:KeyReleased( IN_USE ) then
                        self:SetPercent( 0 )
                    end
                end
            else
                if ply:getJobTable().faction == "Sith Empire" then
                    if ply:GetNWBool( "has_sith_holo", true ) then
                        self:SetPercent( math.Clamp( self:GetPercent() + 0.5, 0, 100 ) )
                        if self:GetPercent() == 100 then
                            ply:SetNWBool( "has_sith_holo", false )
                            MsgAll( Color( 167, 66, 245 ), "[T-FACTIONS] ", Color( 255, 255, 255 ), ply:Nick() .. " has returned the Sith Holocron!" )
                            self:SetPercent( 0 )
                            self:Initialize()
                        end
                    end
                end
            end
        end
	end
end