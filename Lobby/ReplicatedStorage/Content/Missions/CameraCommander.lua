local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("You're Being Recorded").cost({ amount = 525, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1893635204
}).objective({
	id = "objective_1",
	amount = 150000,
	description = "Deal 150,000 damage with the Crook Boss tower",
	filter = { tower = "Crook Boss" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_2",
	amount = 5,
	description = "Triumph any map 5 times with a Crook Boss placed down",
	filter = { tower = "Crook Boss" },
	type = "triumph_map_with_tower"
}).objective({
	id = "objective_3",
	amount = 3,
	description = "Triumph Fallen Mode in Space City 3 times with Crook Boss placed down",
	filter = { difficulty = "Fallen", map = "Space City", tower = "Crook Boss" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 250, type = "xp" }).reward({
	id = "tower",
	skin = "Cybernetic",
	tower = "Crook Boss",
	type = "tower"
})