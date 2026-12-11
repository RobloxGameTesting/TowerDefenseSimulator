local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("A Cold Tyrant").cost({ amount = 525, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1912786548
}).objective({
	id = "support_caravan_uses",
	amount = 30,
	description = "Cast Support Caravan 30 times",
	filter = { ability = "Support Caravan" },
	type = "use_tower_ability"
}).objective({
	id = "fallen_commander_triumphs",
	amount = 3,
	description = "Triumph 3 Fallen matches with Commander placed down.",
	filter = { difficulty = "Fallen", tower = "Commander" },
	type = "triumph_with_tower_on_difficulty"
}).objective({
	id = "level_4_commanders",
	amount = 3,
	description = "Triumph 3 matches with 4 Level 4 Commanders",
	filter = { level = 4, result = "Triumph", tower = "Commander", towerCount = ">=4" },
	type = "quest_tower_match_fully_upgraded"
}).reward({ id = "xp", amount = 250, type = "xp" }).reward({
	id = "tower",
	skin = "Fallen",
	tower = "Commander",
	type = "tower"
})