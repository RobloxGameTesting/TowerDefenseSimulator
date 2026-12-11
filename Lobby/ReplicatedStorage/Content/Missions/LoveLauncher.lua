local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Love Launcher").cost({ amount = 525, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	disabled = true,
	productId = 2916487374
}).objective({
	id = "objective_1",
	amount = 600,
	description = "Fire 600 missiles with Rocketeer",
	filter = {},
	type = "rocketeer_missile_fired"
}).objective({
	id = "objective_2",
	amount = 800000,
	description = "Deal 800,000 damage with Rocketeer",
	filter = { tower = "Rocketeer" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Triumph 2 Molten matches with Rocketeer",
	filter = { difficulty = "Molten", tower = "Rocketeer" },
	type = "triumph_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 250, type = "xp" }).reward({
	id = "tower",
	skin = "Lovestriker",
	tower = "Rocketeer",
	type = "tower"
})