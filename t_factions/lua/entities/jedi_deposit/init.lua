AddCSLuaFile( "cl_init.lua" )
AddCSLuaFile( "shared.lua" )
include( "shared.lua" )

function ENT:Initialize()
    self:SetModel( "models/hunter/blocks/cube075x2x075.mdl" )
    self:SetMaterial( "models/props_foliage/tree_deciduous_01a_trunk" )
    self:PhysicsInit( SOLID_VPHYSICS )
    self:SetMoveType( MOVETYPE_VPHYSICS )
    self:SetSolid( SOLID_VPHYSICS )
    self:DropToFloor()
    self:SetNWBool( "should_have_jedi", true )
    local phys = self:GetPhysicsObject()
    if phys:IsValid() then
        phys:Wake()
    end
    if self:GetNWBool( "should_have_jedi", true ) then
        self.SpawnJedi = ents.Create( "jediholo" )
        self.SpawnJedi:PhysicsInit( SOLID_NONE )
        self.SpawnJedi:SetMoveType( MOVETYPE_NONE )
        self.SpawnJedi:SetParent( self.Entity )
        self.SpawnJedi:SetPos( self.SpawnJedi:GetParent():GetPos() + Vector( 0, 0, 30 ) )
        self.SpawnJedi:Spawn()
        self.SpawnJedi:Activate()
    end
end

function ENT:Use( ply )
	if ply:IsPlayer() then 
        if ply:KeyDown( IN_USE ) then 
            if self:GetNWBool( "should_have_jedi", true ) then
                if ply:getJobTable().faction != "Jedi Order" then
                    if T_FACTIONS.HoloConfig.RestrictedJobs[ply:getJobTable().name] then
                        return
                    end
                    if !GetGlobalBool( "T-FACTIONS.RaidActive", true ) then
                        return
                    end
                    self:SetPercent( math.Clamp( self:GetPercent() + 1, 0, 100 ) )
                    if self:GetPercent() >= 100 then
                        self.SpawnJedi:Remove()
                        self:SetNWBool( "should_have_jedi", false )
                        ply:SetNWBool( "has_jedi_holo", true )
                        MsgAll( Color( 167, 66, 245 ), "[T-FACTIONS] ", Color( 255, 255, 255 ), ply:Nick() .. " has taken the Jedi Holocron!" )
                        self:SetPercent( 0 )
                    elseif ply:KeyReleased( IN_USE ) then
                        self:SetPercent( 0 )
                    end
                end
            else
                if ply:getJobTable().faction == "Jedi Order" then
                    if ply:GetNWBool( "has_jedi_holo", true ) then
                        self:SetPercent( math.Clamp( self:GetPercent() + 0.5, 0, 100 ) )
                        if self:GetPercent() >= 100 then
                            ply:SetNWBool( "has_jedi_holo", false )
                            MsgAll( Color( 167, 66, 245 ), "[T-FACTIONS] ", Color( 255, 255, 255 ), ply:Nick() .. " has returned the Jedi Holocron!" )
                            self:SetPercent( 0 )
                            self:Initialize()
                        end
                    end
                end
            end
        end
	end
end