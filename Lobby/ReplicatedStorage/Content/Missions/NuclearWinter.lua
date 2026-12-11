local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Nuclear Winter").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "REMOVE",
	disabled = true,
	productId = 2677029710
}).objective({
	id = "objective_1",
	amount = 500000,
	description = "Deal 500,000 damage with Mortar tower",
	filter = { tower = "Mortar" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_2",
	amount = 60000,
	description = "Deal 60,000 damage with a Mortar Tower in one match",
	filter = { tower = "Mortar" },
	resetOnFail = true,
	type = "largest_single_damage_enemy_using_tower"
}).objective({
	id = "objective_3",
	amount = 750,
	description = "Create 750 cluster bombs with Mortar",
	filter = {},
	type = "mortar_cluster_bomb"
}).objective({
	id = "objective_4",
	amount = 2,
	description = "Triumph 2 Fallen matches on the map Winter Abyss with Mortar equipped",
	filter = { difficulty = "Fallen", map = "Winter Abyss", tower = "Mortar" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Frost",
	tower = "Mortar",
	type = "tower"
})