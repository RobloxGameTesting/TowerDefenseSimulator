local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Tech Tactician").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true
}).objective({
	id = "call_to_arms_uses",
	amount = 40,
	description = "Use Call to Arms 40 times",
	filter = { ability = "Call Of Arms" },
	type = "use_tower_ability"
}).objective({
	id = "fallen_commander_triumphs",
	amount = 4,
	description = "Triumph Fallen Mode 4 times with Commander used",
	filter = { difficulty = "Fallen", tower = "Commander" },
	type = "triumph_with_tower_on_difficulty"
}).objective({
	id = "hardcore_commander",
	amount = 1,
	description = "Triumph Hardcore with Commander placed down",
	filter = { difficulty = "Easy", mode = "Hardcore", result = "Triumph", tower = "Commander" },
	type = "quest_tower_match_used"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Phantom",
	tower = "Commander",
	type = "tower"
})