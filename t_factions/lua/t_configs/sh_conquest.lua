T_FACTIONS = T_FACTIONS || {}
T_FACTIONS.ConquestConfig = T_FACTIONS.ConquestConfig || {}

-- The command to be typed into chat. Do not put / or ! as this is done already in the code.
T_FACTIONS.ConquestConfig.ConquestCommand = "conquest"

-- How long do the conquest players have to capture the point in phase 1 of the conquest.
T_FACTIONS.ConquestConfig.TimeToCapture = 0.5

-- How long does the conquest offense last in phase 1 of the conquest.
T_FACTIONS.ConquestConfig.PhaseOneTimer = 0.5

-- How much extra time is added to the conquest timer when Phase 2 begins.
T_FACTIONS.ConquestConfig.PhaseTwoTimer = 0.5

-- How long is the cooldown after a conquest before another can be called.
T_FACTIONS.ConquestConfig.ConquestCooldown = 20

-- How long do players have to accept the invite to a conquest.
T_FACTIONS.ConquestConfig.TimeToAccept = 10

-- Teleport conquest players to PLANET instead of POINT.

-- What prefix appears in chat when a command fails or succeeds for conquests.
T_FACTIONS.ConquestConfig.Prefix = "[T-FACTIONS Conquest]"

-- What jobs will NOT receive the conquest invite. Younglings for example.
T_FACTIONS.ConquestConfig.RestrictedJobs = {
	["job name 1"] = true,
	["job name 2"] = true,
}

-- Main Table, read comments for each table value.
T_FACTIONS.ConquestConfig.ConquestLocations = {
	{
		name = "name", -- Name that has to be typed in chat. /conquest valor
		point = "capture point name", -- What is the EXACT name of the capture point in-game.
		allowed = { -- What jobs are allowed to run the command to host conquests on this capture point.
			["job name 1"] = true,
			["job name 2"] = true,
		}
	}, -- Comma
	{
		name = "name", -- Name that has to be typed in chat. /conquest valor
		point = "capture point name", -- What is the EXACT name of the capture point in-game.
		allowed = { -- What jobs are allowed to run the command to host conquests on this capture point.
			["job name 1"] = true,
			["job name 2"] = true,
		}
	}, -- Comma
	{
		name = "name", -- Name that has to be typed in chat. /conquest valor
		point = "capture point name", -- What is the EXACT name of the capture point in-game.
		allowed = { -- What jobs are allowed to run the command to host conquests on this capture point.
			["job name 1"] = true,
			["job name 2"] = true,
		}
	}, -- Comma
}