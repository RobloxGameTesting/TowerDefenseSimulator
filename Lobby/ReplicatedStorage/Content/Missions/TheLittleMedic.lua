local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("The Little Medic").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "REMOVE",
	disabled = true,
	productId = 3372180525
}).objective({
	id = "objective_1",
	amount = 4000,
	description = "Heal 4,000 base health with Medic",
	type = "medic_heal_base_health"
}).objective({
	id = "objective_2",
	amount = 125,
	description = "Cast Medic's Ubercharge Ability 125 Times",
	filter = { ability = "Ubercharge" },
	type = "use_tower_ability"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Triumph 2 Fallen matches on Abyssal Trench with Medic",
	filter = { difficulty = "Fallen", map = "Abyssal Trench", tower = "Medic" },
	type = "triumph_map_with_tower_on_difficulty"
}).objective({
	id = "objective_4",
	amount = 1,
	description = "Triumph a Fallen match on Black Spot Exchange with a Medic",
	filter = { difficulty = "Fallen", map = "Black Spot Exchange", tower = "Medic" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Mermaid",
	tower = "Medic",
	type = "tower"
}).reward({ id = "nametag", tag = "Mermaid", type = "nametag" })