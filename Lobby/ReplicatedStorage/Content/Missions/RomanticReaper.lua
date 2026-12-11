local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Romantic Reaper").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	disabled = true,
	productId = 2916486889
}).objective({
	id = "objective_1",
	amount = 750000,
	description = "Deal 750,000 Damage with Executioner",
	filter = { tower = "Executioner" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_2",
	amount = 1,
	description = "Triumph 1 match of Badlands II with Executioner",
	filter = { difficulty = "Badlands", map = "Badlands II", tower = "Executioner" },
	type = "triumph_map_with_tower_on_difficulty"
}).objective({
	id = "objective_3",
	amount = 2000,
	description = "Get 2,000 kills with Executioner",
	filter = { tower = "Executioner" },
	type = "kill_enemies_with_tower"
}).objective({
	id = "objective_4",
	amount = 1,
	description = "Triumph 1 match of Pizza Party with Executioner",
	filter = { difficulty = "PizzaParty", map = "Pizza Party", tower = "Executioner" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Heartbreak",
	tower = "Executioner",
	type = "tower"
})