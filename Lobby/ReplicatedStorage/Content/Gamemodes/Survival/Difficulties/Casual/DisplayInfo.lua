local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Casual",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Survival"
}