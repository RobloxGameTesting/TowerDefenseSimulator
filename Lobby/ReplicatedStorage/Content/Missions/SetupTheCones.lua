local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Setup the Cones!").cost({ amount = 525, currency = "coins" }).withMetadata({
	expirationPolicy = "REMOVE",
	disabled = true,
	missionSection = "adidas",
	productId = 3594835623
}).objective({
	id = "objective_1",
	amount = 250000,
	description = "Deal 250,000 damage with Trapper",
	filter = { tower = "Trapper" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_2",
	amount = 1000,
	description = "Burn 1000 enemies with Trapper",
	filter = { tower = "Trapper" },
	type = "burn_enemy"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Triumph 2 matches with Trapper placed down on Intermediate difficulty",
	filter = { difficulty = "Intermediate", tower = "Trapper" },
	type = "triumph_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 250, type = "xp" }).reward({
	id = "tower",
	skin = "Crew",
	tower = "Trapper",
	type = "tower"
})