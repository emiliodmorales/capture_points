T_FACTIONS = T_FACTIONS || {}
T_FACTIONS.SoloConfig = T_FACTIONS.SoloConfig || {}

-- What command needs to be typed in chat to open the solo raid menu.
-- DO NOT add ! or / as it does this automatically.
T_FACTIONS.SoloConfig.RaidCommand = "solo"

-- How long, in minutes, should a solo raid last.
T_FACTIONS.SoloConfig.SoloRaidTimer = 0.1

-- How long, in minutes, is the cooldown between solo raids.
T_FACTIONS.SoloConfig.SoloCooldown = 0.5

-- What is the prefix for the chat messages, DO NOT add your message, just the prefix.
T_FACTIONS.SoloConfig.Prefix = "[T-FACTIONS Solo Raid]"

-- What jobs are allowed to do solo raids.
T_FACTIONS.SoloConfig.AllowedJobs = {
	["Sith Empire: Emperor"] = true,
	["Galactic Republic: Grand Master"] = true,
}

T_FACTIONS.SoloConfig.SoloJobs = {
	{
		name = "Galactic Republic: Grand Master", -- JOB NAME, NOT THE TEAM.
		xp = 350, -- How much XP is awarded if the solo raider kills the target.
		credits = 1500, -- How many credits is awarded if the solo raider kills the target.
	},
	{
		name = "Galactic Republic: Master of the Order",
		xp = 300,
		credits = 1000,
	},
	{
		name = "Galactic Republic: Jedi Councillor",
		xp = 250,
		credits = 500,
	},
	{
		name = "Sith Empire: Emperor",
		xp = 350,
		credits = 1500,
	},
	{
		name = "Sith Empire: Emperor's Wrath",
		xp = 300,
		credits = 1000,
	},
	{
		name = "Sith Empire: Dark Councillor",
		xp = 250,
		credits = 500,
	},
}