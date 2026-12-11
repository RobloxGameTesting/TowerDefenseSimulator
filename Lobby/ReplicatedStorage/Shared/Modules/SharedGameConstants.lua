local SharedGameConstants = {
	DEFAULT_BOUNDARY_SIZE = 1.5,
	BOUNDARY_HEIGHT = 1,
	TOWER_SLOT_LEVELS = { [5] = 10 },
	MAX_TOWER_SLOTS = 5,
	MAX_PVP_TOWER_SLOTS = 4,
	MAX_CONSUMABLE_SLOTS = 4,
	MAX_LOADOUT_SLOTS = 4,
	MAX_VIP_LOADOUT_SLOTS = 6,
	IS_PROD = game.GameId == 1176784616,
	GAME_ID = 1176784616,
	GAME_TYPE = workspace.Type.Value,
	LOBBY_MUSIC = "Winter 2024 Lobby",
	LEADERBOARD_TYPES = { "Triumphs", "Experience" },
	VALUE_OBJECT_OVERRIDES = {},
	WM_MECHA_WHITELIST = {
		[230717039] = true,
		[315354328] = true,
		[7972514] = true,
		[97533948] = true
	}
}

for _, v in SharedGameConstants do
	if typeof(v) == "table" then
		table.freeze(v)
	end
end

table.freeze(SharedGameConstants)
return SharedGameConstants