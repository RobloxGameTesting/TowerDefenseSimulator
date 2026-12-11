local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Heartbreaker").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	disabled = true,
	productId = 2916488682
}).objective({
	id = "objective_1",
	amount = 1000,
	description = "Get 1,000 kills with Brawler",
	filter = { tower = "Brawler" },
	type = "kill_enemies_with_tower"
}).objective({
	id = "objective_2",
	amount = 2,
	description = "Triumph 2 matches with 10 Brawlers placed down",
	filter = { amount = 10, tower = "Brawler" },
	type = "triumph_any_map_with_tower_with_count"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Triumph 2 Fallen matches with Brawler",
	filter = { difficulty = "Fallen", tower = "Brawler" },
	type = "triumph_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Lovestriker",
	tower = "Brawler",
	type = "tower"
})