local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("A Mysterious Drifter").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1893636527
}).objective({
	id = "objective_1",
	amount = 1000,
	description = "Defeat 1,000 enemies with the Ranger tower",
	filter = { tower = "Ranger" },
	type = "kill_enemies_with_tower"
}).objective({
	id = "objective_2",
	amount = 1000000,
	description = "Deal 1,000,000 damage in the Badlands",
	filter = { map = "Badlands II" },
	type = "damage_enemy_on_map"
}).objective({
	id = "objective_3",
	amount = 3,
	description = "Triumph Badlands II using Ranger 3 times",
	filter = { difficulty = "Badlands", map = "Badlands II", tower = "Ranger" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Badlands",
	tower = "Ranger",
	type = "tower"
})