local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Intermediate",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Survival"
}