T_FACTIONS = T_FACTIONS or {}
T_FACTIONS.CrystalConfig = T_FACTIONS.CrystalConfig || {}

-- WHat command needs to be typed in chat to save the positions of the entities when all have been spawned in.
T_FACTIONS.CrystalConfig.SaveCommand = "save_crystals"

-- What command needs to be typed in chat to delete the saved positions of the entities. This will delete ALL positions.
-- IMPORTANT: If you plan on CHANGING the positions of current entities then run this command FIRST.
T_FACTIONS.CrystalConfig.DeleteCommand = "delete_crystals"

-- When the entity has been removed, how long should it take to respawn the entity back in, in seconds.
-- Note: it has to be 2 numbers separated with a command so num1, num2
-- The code will pick a number in between these 2 numbers then respawn the entity.
T_FACTIONS.CrystalConfig.TimeToRespawn = 1, 3

-- Prefix when a command is successful or fails.
T_FACTIONS.CrystalConfig.Prefix = "[T-FACTIONS Crystals]"

-- What usergroups are allowed to run the commands save and delete positions of the entity
T_FACTIONS.CrystalConfig.AllowedGroups = {
	["superadmin"] = true,
	["developer"] = true,
}

--[[-------------------------------
	If you wish to add in your own items
	Simply type wos_openadminmenu
	Click the item tab or inventory tab
	And place the NAME inside the ""
	Not the number and name, just the name.
--]]-------------------------------

-- Rartity, out of 100, for the tables below named "WhateverCommon", the higher the number = the higher the chance.
T_FACTIONS.CrystalConfig.CommonRarity = 80

-- Rartity, out of 100, for the tables below named "WhateverRare", the higher the number = the higher the chance.
T_FACTIONS.CrystalConfig.RareRarity = 20

-- What blue and purple crystals are easier to find.
T_FACTIONS.CrystalConfig.BlueCommon = {
	"[Uncommon] Unstable Crystal ( Purple )",
	"[Common] Standard Dark Inner Crystal ( Blue )",
	"[Common] Standard Crystal ( Blue )",
	"[Uncommon] Unstable Crystal ( Blue )",
	"[Uncommon] Unstable Crystal ( Cyan )",
	"[Common] Standard Dark Inner Crystal ( Purple )",
	"[Common] Standard Crystal ( Purple )",
	"[Common] Standard Dark Inner Crystal ( Cyan )",
	"[Common] Standard Crystal ( Purple )",
}

-- What blue and purple crystals are harder to find.
T_FACTIONS.CrystalConfig.BlueRare = {
	"[Rare] Unstable Dark Inner Crystal ( Blue )",
	"[Rare] Corrupted Crystal ( Blue )",
	"[Epic] Hearts Crystal ( Blue )",
	"[Rare] Unstable Dark Inner Crystal ( Purple )",
	"[Rare] Corrupted Crystal ( Purple )",
	"[Epic] Hearts Crystal ( Purple )",
	"[Rare] Unstable Dark Inner Crystal ( Cyan )",
	"[Rare] Corrupted Crystal ( Cyan )",
	"[Epic] Hearts Crystal ( Cyan )",
}

--------------------

-- What green crystals are easier to find.
T_FACTIONS.CrystalConfig.GreenCommon = {
	"[Uncommon] Unstable Crystal ( Green )",
	"[Common] Standard Dark Inner Crystal ( Green )",
	"[Common] Standard Crystal ( Green )",
}

-- What green crystals are harder to find.
T_FACTIONS.CrystalConfig.GreenRare = {
	"[Rare] Corrupted Crystal ( Green )",
	"[Rare] Unstable Dark Inner Crystal ( Green )",
	"[Epic] Hearts Crystal ( Green )",
}

---------------------

-- What orange or red crystals are easier to find.
T_FACTIONS.CrystalConfig.OrangeCommon = {
	"[Uncommon] Unstable Crystal ( Orange )",
	"[Common] Standard Dark Inner Crystal ( Orange )",
	"[Common] Standard Crystal ( Orange )",
	"[Uncommon] Unstable Crystal ( Red )",
	"[Common] Standard Dark Inner Crystal ( Red )",
	"[Common] Standard Crystal ( Red )",
	"[Common] Standard Dark Inner Crystal ( Pink )",
	"[Common] Standard Crystal ( Pink )",
	"[Uncommon] Unstable Crystal ( Pink )",
}

-- What orange or red crystals are harder to find.
T_FACTIONS.CrystalConfig.OrangeRare = {
	"[Rare] Corrupted Crystal ( Orange )",
	"[Rare] Unstable Dark Inner Crystal ( Orange )",
	"[Epic] Hearts Crystal ( Orange )",
	"[Rare] Corrupted Crystal ( Red )",
	"[Rare] Unstable Dark Inner Crystal ( Red )",
	"[Epic] Hearts Crystal ( Red )",
}

----------------------

-- What white crystals are easier to find.
T_FACTIONS.CrystalConfig.WhiteCommon = {
	"[Uncommon] Unstable Crystal ( White )",
	"[Common] Standard Dark Inner Crystal ( White )",
	"[Common] Standard Crystal ( White )",
}

-- What white crystals are harder to find.
T_FACTIONS.CrystalConfig.WhiteRare = {
	"[Rare] Corrupted Crystal ( White )",
	"[Rare] Unstable Dark Inner Crystal ( White )",
	"[Epic] Hearts Crystal ( White )",
}

-----------------------

-- What yellow crystals are easier to find.
T_FACTIONS.CrystalConfig.YellowCommon = {
	"[Uncommon] Unstable Crystal ( Yellow )",
	"[Common] Standard Dark Inner Crystal ( Yellow )",
}

-- What yellow crystals are harder to find.
T_FACTIONS.CrystalConfig.YellowRare = {
	"[Rare] Corrupted Crystal ( Yellow )",
	"[Rare] Unstable Dark Inner Crystal ( Yellow )",
	"[Epic] Hearts Crystal ( Yellow )",
}