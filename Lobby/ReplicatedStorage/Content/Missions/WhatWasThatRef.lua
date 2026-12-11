local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("What was that Ref?!").cost({ amount = 525, currency = "coins" }).withMetadata({
	expirationPolicy = "REMOVE",
	disabled = true,
	missionSection = "adidas",
	productId = 3594835830
}).objective({
	id = "objective_1",
	amount = 1250,
	description = "Defeat 1,250 enemies with Assassin",
	filter = { tower = "Assassin" },
	type = "kill_enemies_with_tower"
}).objective({
	id = "objective_2",
	amount = 400000,
	description = "Deal 400,000 damage with Assassin",
	filter = { tower = "Assassin" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_3",
	amount = 35000,
	description = "Deal 35,000 damage with an Assassin tower in one match",
	filter = { tower = "Assassin" },
	resetOnFail = true,
	type = "largest_single_damage_enemy_using_tower"
}).reward({ id = "xp", amount = 250, type = "xp" }).reward({
	id = "tower",
	skin = "Crew",
	tower = "Assassin",
	type = "tower"
})