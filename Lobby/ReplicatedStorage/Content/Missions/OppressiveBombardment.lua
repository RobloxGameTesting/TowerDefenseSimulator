local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Oppressive Bombardment").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1902866587
}).objective({
	id = "objective_1",
	amount = 2000,
	description = "Defeat 2,000 enemies with the Mortar tower",
	filter = { tower = "Mortar" },
	type = "kill_enemies_with_tower"
}).objective({
	id = "objective_2",
	amount = 500,
	description = "Create 500 cluster bombs with Mortar",
	filter = {},
	type = "mortar_cluster_bomb"
}).objective({
	id = "objective_3",
	amount = 400000,
	description = "Deal 400,000 damage with Mortar tower",
	filter = { tower = "Mortar" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_4",
	amount = 2,
	description = "Triumph 2 Fallen matches with Mortar placed down",
	filter = { difficulty = "Fallen", tower = "Mortar" },
	type = "triumph_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Fallen",
	tower = "Mortar",
	type = "tower"
})