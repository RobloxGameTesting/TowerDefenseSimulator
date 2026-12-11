local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Hazardous Haste").cost({ amount = 1000, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1893635956
}).objective({
	id = "accelerator_damage",
	amount = 750000,
	description = "Deal 750,000 damage with Accelerator tower",
	filter = { tower = "Accelerator" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "accelerator_single_match_damage",
	amount = 75000,
	description = "Deal 75,000 damage with an Accelerator tower in one match",
	filter = { tower = "Accelerator" },
	resetOnFail = true,
	type = "damage_enemy_from_tower"
}).objective({
	id = "hardcore_accelerator",
	amount = 1,
	description = "Triumph Hardcore with Accelerator placed down",
	filter = { difficulty = "Easy", mode = "Hardcore", result = "Triumph", tower = "Accelerator" },
	type = "quest_tower_match_used"
}).objective({
	id = "polluted_wasteland_accelerator",
	amount = 2,
	description = "Complete Polluted Wasteland using Accelerator 2 times",
	filter = {
		difficulty = "PollutedWasteland",
		map = "Polluted Wasteland II",
		tower = "Accelerator"
	},
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 400, type = "xp" }).reward({
	id = "tower",
	skin = "Nuclear",
	tower = "Accelerator",
	type = "tower"
})