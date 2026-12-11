local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Stats = {
	ReplicatorData = {},
	Range = 25,
	TargetingMode = Enum2.TargetingMode.Strongest,
	Class = "Flying",
	Modifiers = 0,
	Damage = 300,
	Cooldown = 0.25,
	DefaultPrice = 75000,
	PriceIncrease = 50000,
	DefaultCashReward = 0,
	SplitAmount = true
}

local set = { [Enum2.Modifier.Hidden] = true, [Enum2.Modifier.Flying] = true }
Stats.Modifiers = set
return Stats