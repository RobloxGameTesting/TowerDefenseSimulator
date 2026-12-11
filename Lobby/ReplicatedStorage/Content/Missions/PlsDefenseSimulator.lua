local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Pls Defense Simulator").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "REMOVE",
	disabled = true,
	productId = 2656976237
}).objective({
	id = "fallen_simplicity_farm",
	amount = 2,
	description = "Triumph 2 Fallen matches on Simplicity with a Farm placed down",
	filter = { difficulty = "Fallen", map = "Simplicity", tower = "Farm" },
	type = "triumph_map_with_tower_on_difficulty"
}).objective({
	id = "farm_cash",
	amount = 800000,
	description = "Make 800,000 cash from Farm",
	filter = {},
	type = "earn_cash_with_farm"
}).objective({
	id = "hardcore_farm",
	amount = 1,
	description = "Triumph Hardcore with Farm placed down.",
	filter = { difficulty = "Easy", mode = "Hardcore", result = "Triumph", tower = "Farm" },
	type = "quest_tower_match_used"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Booth",
	tower = "Farm",
	type = "tower"
})