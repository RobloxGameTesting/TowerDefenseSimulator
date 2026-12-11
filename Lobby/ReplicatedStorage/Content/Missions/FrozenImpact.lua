local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Frozen Impact").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1912786757
}).objective({
	id = "objective_1",
	amount = 1200,
	description = "Freeze 1200 Enemies with Sledger",
	filter = { tower = "Sledger" },
	type = "frost_enemy"
}).objective({
	id = "objective_2",
	amount = 300,
	description = "Hit 3 enemies at once 300 times",
	filter = { hitCount = ">=3" },
	type = "sledger_multi_hit"
}).objective({
	id = "objective_3",
	amount = 400000,
	description = "Deal 400,000 damage with Sledger tower",
	filter = { tower = "Sledger" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_4",
	amount = 2,
	description = "Triumph 2 Fallen matches with Sledger placed down",
	filter = { difficulty = "Fallen", tower = "Sledger" },
	type = "triumph_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Fallen",
	tower = "Sledger",
	type = "tower"
})