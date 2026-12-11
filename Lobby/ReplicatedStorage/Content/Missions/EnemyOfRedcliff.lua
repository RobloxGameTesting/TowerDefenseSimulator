local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Enemy of Redcliff").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "REMOVE",
	disabled = true,
	productId = 3236702677
}).objective({
	id = "objective_1",
	amount = 2500,
	description = "Stun 2500 enemies with Electroshocker",
	filter = { tower = "Electroshocker" },
	type = "shock_enemy"
}).objective({
	id = "objective_2",
	amount = 1,
	description = "Triumph in the Hunt Event with Electroshocker",
	filter = { map = "Huevous Hunt V2", tower = "Electroshocker" },
	type = "triumph_map_with_tower_on_map"
}).objective({
	id = "objective_3",
	amount = 600000,
	description = "Deal 600,000 damage with Electroshocker",
	filter = { tower = "Electroshocker" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_4",
	amount = 1,
	description = "Triumph in a game of Fallen with 4 level 5 Electroshockers",
	filter = { amount = ">=4", difficulty = "Fallen", level = 5, tower = "Electroshocker" },
	type = "triumph_with_level_tower_on_difficulty"
}).objective({
	id = "objective_5",
	amount = 1,
	description = "Triumph in the Hunt Event with Electroshocker",
	filter = { map = "Huevous Hunt V2", tower = "Electroshocker" },
	type = "triumph_map_with_tower_on_map"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Korblox",
	tower = "Electroshocker",
	type = "tower"
})