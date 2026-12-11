local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("🇺🇸 Rise for the Pledge!").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	disabled = true,
	productId = 3321971891
}).objective({
	id = "objective_1",
	amount = 2,
	description = "Triumph 2 Matches on Forest Camp",
	filter = { map = "Forest Camp" },
	order = 1,
	type = "triumph_map"
}).objective({
	id = "objective_2",
	amount = 2,
	description = "Triumph 2 Matches on Tropical Isles",
	filter = { map = "Tropical Isles" },
	order = 2,
	type = "triumph_map"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Triumph 2 Matches on Moon Base",
	filter = { map = "Moon Base" },
	order = 3,
	type = "triumph_map"
}).objective({
	id = "objective_4",
	amount = 2,
	description = "Triumph 2 Matches on Deserted Village",
	filter = { map = "Deserted Village" },
	order = 4,
	type = "triumph_map"
}).objective({
	id = "objective_5",
	amount = 1000000,
	description = "Deal 1,000,000 Damage",
	order = 5,
	type = "damage_enemy"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	tower = "Firework Technician",
	type = "tower"
})