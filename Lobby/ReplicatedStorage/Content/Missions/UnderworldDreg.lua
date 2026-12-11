local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("The Underworld Dreg").cost({ amount = 525, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1894538651
}).objective({
	id = "objective_1",
	amount = 5,
	description = "Triumph any map 5 times with a Scout placed down",
	filter = { tower = "Scout" },
	type = "triumph_map_with_tower"
}).objective({
	id = "objective_2",
	amount = 250000,
	description = "Deal 250,000 Damage with Scout",
	filter = { tower = "Scout" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Triumph 2 Fallen matches with Scout placed down",
	filter = { difficulty = "Fallen", tower = "Scout" },
	type = "triumph_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 250, type = "xp" }).reward({
	id = "tower",
	skin = "Fallen",
	tower = "Scout",
	type = "tower"
})