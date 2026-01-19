T_FACTIONS = T_FACTIONS || {}
T_FACTIONS.CrystalConfig = T_FACTIONS.CrystalConfig || {}

AddCSLuaFile( "cl_init.lua" )
AddCSLuaFile( "shared.lua" )
include( "shared.lua" )

local pos

function ENT:Initialize()

	local GetSkins = {
		0,
		1,
		2,
		4,
		5,
	}

    self:SetModel( "models/starwars/syphadias/props/sw_tor/bioware_ea/items/harvesting/crystals/crystal_solid_small.mdl" ) -- Model used from SWTOR Prop Pack.
    self:PhysicsInit( SOLID_VPHYSICS )
    self:SetMoveType( MOVETYPE_NONE )
    self:SetSolid( SOLID_VPHYSICS )
    self:SetSkin( table.Random( GetSkins ) )
	self:DropToFloor()
	local getphys = self:GetPhysicsObject()
    if IsValid( getphys ) then
        getphys:Wake()
    end
	pos = self:GetPos()
end

local EasyBlue = table.Random( T_FACTIONS.CrystalConfig.BlueCommon )
local RareBlue = table.Random( T_FACTIONS.CrystalConfig.BlueRare )
local EasyGreen = table.Random( T_FACTIONS.CrystalConfig.GreenCommon )
local RareGreen = table.Random( T_FACTIONS.CrystalConfig.GreenRare )
local EasyOrange = table.Random( T_FACTIONS.CrystalConfig.OrangeCommon )
local RareOrange = table.Random( T_FACTIONS.CrystalConfig.OrangeRare )
local EasyWhite = table.Random( T_FACTIONS.CrystalConfig.WhiteCommon )
local RareWhite = table.Random( T_FACTIONS.CrystalConfig.WhiteRare )
local EasyYellow = table.Random( T_FACTIONS.CrystalConfig.YellowCommon )
local RareYellow = table.Random( T_FACTIONS.CrystalConfig.YellowRare )

function ENT:ReplaceOnRemove()
	timer.Simple( math.random( T_FACTIONS.CrystalConfig.TimeToRespawn ), function()
	local spawn = ents.Create( "sgn_crystals" )
		spawn:SetPos( pos )
		spawn:Spawn()
		self.RemovedByUse = false
	end )
end

function ENT:Think()

    for k, v in pairs(player.GetAll()) do
	
        local GetWep = v:GetActiveWeapon()
        local trace = v:GetEyeTrace()
        local traceEnt = trace.Entity
		
        if IsValid( traceEnt ) && trace.Entity == self then 
			if GetWep.IsLightsaber then
				if GetWep._ForceMeditating || GetWep._ForceChanneling then
					if v:GetPos():DistToSqr( traceEnt:GetPos() ) < 100 * 100 then
						self:SetPercent( self:GetPercent() + 5 )
						self:SetActivator( v )
						
						if self:GetPercent() >= 100 then
							rnd = math.random( math.random( 0, 90 ), 100 )
							if self:GetSkin() == 0 then -- Model Skin 0 is blue so we want blue crystals.
								if ( rnd > T_FACTIONS.CrystalConfig.RareRarity || rnd >= T_FACTIONS.CrystalConfig.CommonRarity ) && rnd <= 100 then
									wOS:HandleItemPickup( v, EasyBlue )
								elseif rnd <= T_FACTIONS.CrystalConfig.RareRarity && rnd >= 0 then
									wOS:HandleItemPickup( v, RareBlue )
								end
							end
							
							if self:GetSkin() == 1 then -- Model Skin 1 is green so we want green crystals.
								if rnd > T_FACTIONS.CrystalConfig.RareRarity && rnd <= 100 then
									wOS:HandleItemPickup( v, EasyGreen )
								elseif rnd <= T_FACTIONS.CrystalConfig.RareRarity && rnd >= 0 then
									wOS:HandleItemPickup( v, RareGreen )
								end
							end
							
							if self:GetSkin() == 2 then -- Model Skin 2 is orange so we want orange crystals.
								if rnd > T_FACTIONS.CrystalConfig.RareRarity && rnd <= 100 then
									wOS:HandleItemPickup( v, EasyOrange )
								elseif rnd <= T_FACTIONS.CrystalConfig.RareRarity && rnd >= 0 then
									wOS:HandleItemPickup( v, RareOrange )
								end
							end
							
							if self:GetSkin() == 4 then -- Model Skin 4 is white so we want white crystals.
								if rnd > T_FACTIONS.CrystalConfig.RareRarity && rnd <= 100 then
									wOS:HandleItemPickup( v, EasyWhite )
								elseif rnd <= T_FACTIONS.CrystalConfig.RareRarity && rnd >= 0 then
									wOS:HandleItemPickup( v, RareWhite )
								end
							end
							
							if self:GetSkin() == 5 then -- Model Skin 5 is yellow so we want yellow crytals.
								if rnd > T_FACTIONS.CrystalConfig.RareRarity && rnd <= 100 then
									wOS:HandleItemPickup( v, EasyYellow )
								elseif rnd <= T_FACTIONS.CrystalConfig.RareRarity && rnd >= 0 then
									wOS:HandleItemPickup( v, RareYellow )
								end
							end
							self:SetActivator( nil )
							SafeRemoveEntity( self )
							self.RemovedByUse = true
							self:NextThink( CurTime() + 1 )
						end
					end
				end
			end
        end
		
        if v:GetPos():DistToSqr( traceEnt:GetPos() ) > 100 * 100 then
            self:SetActivator( nil )
            self:SetPercent( 0 )
        end
    end
end

function ENT:OnRemove()
	if self.RemovedByUse then
		pos = self:GetPos()
		self:SetActivator( nil )
		self:ReplaceOnRemove()
		SafeRemoveEntity( self )
	end
end