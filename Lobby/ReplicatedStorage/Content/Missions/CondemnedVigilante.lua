local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Condemned Vigilante").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1902866143
}).objective({
	id = "objective_1",
	amount = 60000,
	description = "With Cowboy Collect 60,000 Cash",
	filter = {},
	type = "earn_cash_with_cowboy"
}).objective({
	id = "objective_2",
	amount = 250000,
	description = "Deal 250,000 Damage with Cowboy",
	filter = { tower = "Cowboy" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_3",
	amount = 1,
	description = "Triumph Badlands with Cowboy placed on the map",
	filter = { difficulty = "Badlands", map = "Badlands II", tower = "Cowboy" },
	type = "triumph_map_with_tower_on_difficulty"
}).objective({
	id = "objective_4",
	amount = 2,
	description = "Complete 2 Fallen matches on the map Dusty Bridges with Cowboy placed down",
	filter = { difficulty = "Fallen", map = "Dusty Bridges", tower = "Cowboy" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Fallen",
	tower = "Cowboy",
	type = "tower"
})