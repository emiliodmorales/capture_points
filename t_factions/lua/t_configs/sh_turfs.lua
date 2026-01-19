AddCSLuaFile()

T_FACTIONS = T_FACTIONS || {}
T_FACTIONS.TurfConfig = T_FACTIONS.TurfConfig || {}
Turf = Turf || {}

-- How long, in seconds, should it take to capture a point.
T_FACTIONS.TurfConfig.CaptureTime = 20

-- How many credits does each player who captures the point get.
T_FACTIONS.TurfConfig.CaptureReward = 500

-- Same as above but this one is XP.
T_FACTIONS.TurfConfig.CaptureXPReward = 450

-- How many credits does a player get for killing a player on the capture point.
T_FACTIONS.TurfConfig.KillReward = 150

T_FACTIONS.TurfConfig.Teams = {
	["Light Side"] = { -- DO NOT CHANGE THIS LINE.
		"Jedi Category 1", -- You can change or add to this, what job categories are Jedi.
		"Jedi Category 2",
	},
	["Dark Side"] = { -- DO NOT CHANGE THIS LINE.
		"Sith Category 1", -- You can change or add to this, what job categories are Sith.
		"Sith Category 2",
	},
}

-- This is for optimization, the point will fade away from the players view at a certain distance.
-- This value changes the distance at what it fades at so the player can stop rendering it.
-- If you don't know how this works then leave it at 3072.
T_FACTIONS.TurfConfig.FadeDistance = 3072