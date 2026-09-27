--!strict
-- Shared gameplay configuration. Keep tunable values here, out of the logic.

local Config = {
	GameName = "RobloxGame",
	StartingCoins = 0,
	MaxCoins = 1_000_000,
	AutosaveIntervalSeconds = 60,
}

return table.freeze(Config)
