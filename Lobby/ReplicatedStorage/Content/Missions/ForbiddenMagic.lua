local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Forbidden Magic").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1912786652
}).objective({
	id = "objective_1",
	amount = 750,
	description = "Defeat 750 enemies with the Necromancer tower",
	filter = { tower = "Necromancer" },
	type = "kill_enemies_with_tower"
}).objective({
	id = "objective_2",
	amount = 2,
	description = "Triumph Fallen mode in Necropolis 2 times with Necromancer placed down",
	filter = { difficulty = "Fallen", map = "Necropolis", tower = "Necromancer" },
	type = "triumph_map_with_tower_on_difficulty"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Triumph Fallen mode 2 times with 3 Level 4 Necromancers",
	filter = { amount = ">=3", difficulty = "Fallen", level = 4, tower = "Necromancer" },
	type = "triumph_with_level_tower_on_difficulty"
}).reward({ id = "xp", amount = 250, type = "xp" }).reward({
	id = "tower",
	skin = "Fallen",
	tower = "Necromancer",
	type = "tower"
})