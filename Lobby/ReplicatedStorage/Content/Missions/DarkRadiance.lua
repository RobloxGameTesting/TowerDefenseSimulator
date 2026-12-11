local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Dark Radiance").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1902865545
}).objective({
	id = "accelerator_overcharge",
	amount = 120000,
	description = "Use 120,000 overcharge with Accelerator",
	filter = {},
	type = "overcharge_accelerator"
}).objective({
	id = "accelerator_kills",
	amount = 5000,
	description = "Get 5,000 Kills with Accelerator",
	filter = { tower = "Accelerator" },
	type = "kill_enemies_with_tower"
}).objective({
	id = "fallen_accelerator_triumphs",
	amount = 2,
	description = "Triumph 2 Fallen matches with Accelerator placed down",
	filter = { difficulty = "Fallen", tower = "Accelerator" },
	type = "triumph_with_tower_on_difficulty"
}).objective({
	id = "hardcore_accelerator",
	amount = 1,
	description = "Triumph Hardcore with Accelerator placed down",
	filter = { difficulty = "Easy", mode = "Hardcore", result = "Triumph", tower = "Accelerator" },
	type = "quest_tower_match_used"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Fallen",
	tower = "Accelerator",
	type = "tower"
})