local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("The Ducky went down to Georgia").cost({
	amount = 825,
	currency = "coins"
}).withMetadata({ expirationPolicy = "REMOVE", disabled = true, productId = 3272686149 }).objective({
	id = "objective_1",
	amount = 75000,
	description = "Generate 75,000 Cash with DJ's Ability",
	filter = {},
	type = "dj_cash_income"
}).objective({
	id = "objective_2",
	amount = 60000,
	description = "Deal 60,000 damage with DJ Booth",
	filter = {},
	type = "dj_deal_damage"
}).objective({
	id = "objective_3",
	amount = 1,
	description = "Finish a match with 15 Towers in the DJ Booth's range",
	filter = { count = ">=15" },
	type = "triumph_with_dj_with_towers_in_range"
}).objective({
	id = "objective_4",
	amount = 2,
	description = "Triumph in 2 Fallen matches with DJ Booth",
	filter = { difficulty = "Fallen", tower = "DJ Booth" },
	type = "triumph_with_tower_on_difficulty"
}).objective({
	id = "objective_5",
	amount = 1,
	description = "Triumph in the Ducky Event on Hard with DJ Booth",
	filter = { difficulty = "Hard", map = "Bathroom Approach", tower = "DJ Booth" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Ducky",
	tower = "DJ Booth",
	type = "tower"
}).reward({ id = "nametag", tag = "DuckyBath", type = "nametag" })