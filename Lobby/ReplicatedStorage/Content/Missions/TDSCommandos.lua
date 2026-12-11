local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("T.D.S. Commandos").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 2660658950
}).objective({
	id = "objective_1",
	amount = 800000,
	description = "Deal 800,000 damage with Commando",
	filter = { tower = "Commando" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_2",
	amount = 500,
	description = "Cast 500 missiles from Commando",
	filter = { tower = "Commando" },
	type = "cast_missile_from_tower"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Triumph 2 Fallen Matches on Cyber City with Commando placed down.",
	filter = { difficulty = "Fallen", map = "Cyber City", tower = "Commando" },
	type = "triumph_map_with_tower_on_difficulty"
}).objective({
	id = "objective_4",
	amount = 2,
	description = "Triumph 2 Fallen Matches on Space City with Commando placed down.",
	filter = { difficulty = "Fallen", map = "Space City", tower = "Commando" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Trooper",
	tower = "Commando",
	type = "tower"
})