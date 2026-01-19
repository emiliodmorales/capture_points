T_FACTIONS = T_FACTIONS || {}
T_FACTIONS.RaidConfig = T_FACTIONS.RaidConfig || {}

-- Config for FACTION RAID ONLY.

-- How long does a faction raid last.
T_FACTIONS.RaidConfig.FactionRaidTimer = 0.5

-- How long is the cooldown between faction raids.
T_FACTIONS.RaidConfig.FactionRaidCooldown = 0.1

-- How long do players have to accept the invite to a faction raid.
T_FACTIONS.RaidConfig.TimeToAccept = 2 

-- How many defenders must NOT be AFK for a raid to be allowed.
T_FACTIONS.RaidConfig.TotalPlayers = 5

-- What command needs to be typed into chat for a faction raid, don't put ! or / as this is done in the code by default.
T_FACTIONS.RaidConfig.FactionRaidCommand = "raid"

-- If JEDI are being raided, what point does the attacker need to stand on if they have a holo to win the raid.
T_FACTIONS.RaidConfig.TythonWinPoint = "Tython A"

-- If SITH are being raided, what point does the attacker need to stand on if they have a holo to win the raid.
T_FACTIONS.RaidConfig.KorribanWinPoint = "Korriban A"

-- If EE are being raided, what point does the attacker need to stand on if they have a holo to win the raid.
T_FACTIONS.RaidConfig.TatooineWinPoint = "Tatooine A"

-- What prefix appears in chat when a raid command fails or succeeds. Don't put the message or a space after the prefix.
T_FACTIONS.RaidConfig.Prefix = "[T-FACTIONS Raid]"

-- What jobs are allowed to call faction raids.
T_FACTIONS.RaidConfig.AllowedJobs = {
	["Sith Empire: Emperor"] = true,
	["Sith Job 2"] = true,
	["Galactic Republic: Grand Master"] = true,
	["Jedi Job 2"] = true,
	["EE Job 1"] = true,
	["EE Job 2"] = true,
}

-- What jobs will NOT receive the faction raid invite. Younglings for example.
T_FACTIONS.RaidConfig.RestrictedJobs = {
	["Galactic Republic: Jedi Youngling"] = true,
	["Sith Empire: Sith Youngling"] = true,
}

-- Main Table, read comments for each table value.
T_FACTIONS.RaidConfig.Factions = {
	{
		name = "Jedi", -- Name that has to be typed in chat, keep this 1 word.
		display = "Jedi Order", -- MUST be either Jedi Order or Sith Empire. This will appear on the small menu when raid is active.
	}, -- Comma.
	{
		name = "Sith",
		display = "Sith Empire",
	},
}