local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Frost",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Survival"
}