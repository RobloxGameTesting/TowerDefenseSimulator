local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Unyielding Shooter").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1894538249
}).objective({
	id = "objective_1",
	amount = 2,
	description = "Triumph Fallen mode 2 times with Minigunner tower placed down",
	filter = { difficulty = "Fallen", tower = "Minigunner" },
	type = "triumph_with_tower_on_difficulty"
}).objective({
	id = "objective_2",
	amount = 800000,
	description = "Deal 800,000 Damage with Minigunner tower",
	filter = { tower = "Minigunner" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Triumph 2 Fallen matches with minigunner on the map Winter Stronghold",
	filter = { difficulty = "Fallen", map = "Winter Stronghold", tower = "Minigunner" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Fallen",
	tower = "Minigunner",
	type = "tower"
})