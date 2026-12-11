local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Joker of Hearts").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	disabled = true,
	productId = 2916488117
}).objective({
	id = "objective_1",
	amount = 3000,
	description = "Burn 3000 enemies with Jester",
	filter = { tower = "Jester" },
	type = "burn_enemy"
}).objective({
	id = "objective_2",
	amount = 10000,
	description = "Chill 10000 enemies with Jester",
	filter = { tower = "Jester" },
	type = "frost_enemy"
}).objective({
	id = "objective_3",
	amount = 75000,
	description = "Poison 75000 enemies with Jester",
	filter = { tower = "Jester" },
	type = "posion_enemy"
}).objective({
	id = "objective_4",
	amount = 1200,
	description = "Confuse 1200 enemies with Jester",
	filter = { tower = "Jester" },
	type = "confuse_enemy"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Heartbreak",
	tower = "Jester",
	type = "tower"
})