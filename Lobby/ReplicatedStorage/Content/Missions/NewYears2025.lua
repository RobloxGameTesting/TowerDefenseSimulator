local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Happy New Years!").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	disabled = true,
	productId = 2677030196
}).objective({
	id = "objective_1",
	amount = 2,
	description = "Triumph 2 matches of Intermediate",
	filter = { difficulty = "Intermediate" },
	type = "triumph_gamemode_by_difficulty"
}).objective({
	id = "objective_2",
	amount = 500000,
	description = "Deal 500,000 Damage",
	type = "damage_enemy"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Triumph 2 matches of Molten",
	filter = { difficulty = "Molten" },
	type = "triumph_gamemode_by_difficulty"
}).objective({
	id = "objective_4",
	amount = 1000000,
	description = "Deal 1,000,000 Damage",
	type = "damage_enemy"
}).objective({
	id = "objective_5",
	amount = 2,
	description = "Triumph 2 matches of Fallen",
	filter = { difficulty = "Fallen" },
	type = "triumph_gamemode_by_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	tower = "Firework Technician",
	type = "tower"
})