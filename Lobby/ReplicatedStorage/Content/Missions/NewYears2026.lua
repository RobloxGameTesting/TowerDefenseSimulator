local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Goodbye 2025!").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	disabled = true,
	productId = 3494492837
}).objective({
	id = "objective_1",
	amount = 1,
	description = "Triumph a match on Coral Deep on Fallen",
	filter = { difficulty = "Fallen", map = "Coral Deep" },
	progressType = "SET_VALUE",
	type = "triumph_map_on_difficulty"
}).objective({
	id = "objective_2",
	amount = 1,
	description = "Triumph a match on Midnight Issue on Fallen",
	filter = { difficulty = "Fallen", map = "Midnight Issue" },
	progressType = "SET_VALUE",
	type = "triumph_map_on_difficulty"
}).objective({
	id = "objective_3",
	amount = 1,
	description = "Triumph a match on Northern Lights on Frost",
	filter = { difficulty = "Frost", map = "Northern Lights" },
	progressType = "SET_VALUE",
	type = "triumph_map_on_difficulty"
}).objective({
	id = "objective_4",
	amount = 1000000,
	description = "Deal 1,000,000 Damage",
	type = "damage_enemy"
}).objective({
	id = "objective_5",
	amount = 2,
	description = "Triumph 2 matches of Frost Mode",
	filter = { difficulty = "Frost" },
	type = "triumph_gamemode_by_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "2026",
	tower = "Firework Technician",
	type = "tower"
})