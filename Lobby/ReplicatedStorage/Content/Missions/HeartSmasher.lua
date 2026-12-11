local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Heart Smasher").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	disabled = true,
	productId = 2916488480
}).objective({
	id = "objective_1",
	amount = 500000,
	description = "Deal 500,000 damage with Sledger",
	filter = { tower = "Sledger" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_2",
	amount = 2,
	description = "Triumph 2 Molten matches with Sledger place down",
	filter = { difficulty = "Molten", tower = "Sledger" },
	type = "triumph_with_tower_on_difficulty"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Triumph 2 matches with 6 level 5 Sledgers placed down",
	filter = { amount = ">=6", level = 5, tower = "Sledger" },
	type = "triumph_with_level_tower"
}).objective({
	id = "objective_4",
	amount = 2,
	description = "Triumph 2 Fallen matches with Sledger placed down",
	filter = { difficulty = "Fallen", tower = "Sledger" },
	type = "triumph_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Chocolatier",
	tower = "Sledger",
	type = "tower"
})