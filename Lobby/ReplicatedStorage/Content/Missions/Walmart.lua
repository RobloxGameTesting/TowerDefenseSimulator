local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Place Farm. Live Better").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "REMOVE",
	disabled = true
}).objective({
	id = "objective_1",
	amount = 400000,
	description = "Make 400,000 cash with Farm",
	filter = {},
	type = "earn_cash_with_farm"
}).objective({
	id = "objective_2",
	amount = 1,
	description = "Triumph on Retro Zone with 6 fully upgraded Farms.",
	filter = {
		level = 5,
		map = "Retro Zone",
		result = "Triumph",
		tower = "Farm",
		towerCount = ">=6"
	},
	type = "quest_tower_match_fully_upgraded"
}).objective({
	id = "objective_3",
	amount = 1,
	description = "Triumph with Farm on U-Turn",
	filter = { map = "U-Turn", tower = "Farm" },
	type = "triumph_map_with_tower_on_map"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Discovered",
	tower = "Farm",
	type = "tower"
})