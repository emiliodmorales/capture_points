ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Jedi Deposit"
ENT.Spawnable = true
ENT.Author = "Tood"
ENT.Category = "T-FACTIONS Holocrons"

function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 1, "Picker" )
	self:NetworkVar( "Float", 2, "Percent" )
	self:NetworkVar( "Entity", 3, "Dropper" )
end