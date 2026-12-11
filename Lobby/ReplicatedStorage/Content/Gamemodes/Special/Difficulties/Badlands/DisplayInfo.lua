local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Badlands",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Special"
}