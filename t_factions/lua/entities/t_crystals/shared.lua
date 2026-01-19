ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.Author = "Tood/The Toodster"

ENT.Spawnable = true 
ENT.AdminOnly = true 

ENT.PrintName = "Crystal Formation"
ENT.Category = "Tood's Crystal Formations."

function ENT:SetupDataTables()
    
    self:NetworkVar( "Entity", 1, "Activator", { 
        KeyName = "Activator", 
        Edit = { type = "Entity", order = 1 } 
    } )
    
    self:NetworkVar( "Int", 2, "VisibleBar", {
        KeyName = "VisibleBar",
        Edit = { type = "Int", min = 1, max = 2, order = 1 }
    })

    self:NetworkVar( "Int", 1, "Percent", { 
        KeyName = "Percent", 
        Edit = { type = "Int", min = 0, max = 100, order = 1 } 
    } )
    
end