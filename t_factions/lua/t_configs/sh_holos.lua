T_FACTIONS = T_FACTIONS || {}
T_FACTIONS.HoloConfig = T_FACTIONS.HoloConfig || {}

-- What jobs are restricted from capturing holocrons. Youngling for example.
T_FACTIONS.HoloConfig.RestrictedJobs = {
	["job name 1"] = true,
	["job name 2"] = true,
}

-- Model of the jedi holocron.
T_FACTIONS.HoloConfig.JediHolo = "models/props_combine/breenglobe.mdl"

-- Model of the sith holocron.
T_FACTIONS.HoloConfig.SithHolo = "models/props_combine/breenglobe.mdl"

-- How much XP is given to whoever deposits the holocron.
T_FACTIONS.HoloConfig.XPReward = 50000