local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Fallen Angel").cost({ amount = 525, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1914326855
}).objective({
	id = "objective_1",
	amount = 100,
	description = "Cast Ubercharge 100 Times",
	filter = { ability = "Ubercharge" },
	type = "use_tower_ability"
}).objective({
	id = "objective_2",
	amount = 3,
	description = "Triumph 3 maps with 4 Level 5 Medics (Fully upgraded Medics)",
	filter = { amount = ">=4", level = 5, tower = "Medic" },
	type = "triumph_with_level_tower"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Triumph Fallen mode 2 times on Wrecked Battlefield II with Medic Placed down",
	filter = { difficulty = "Fallen", map = "Wrecked Battlefield II", tower = "Medic" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 250, type = "xp" }).reward({
	id = "tower",
	skin = "Fallen",
	tower = "Medic",
	type = "tower"
})