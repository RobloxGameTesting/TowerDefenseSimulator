local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Pizza Party",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Special"
}