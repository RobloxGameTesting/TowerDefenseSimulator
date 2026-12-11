local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Fallen",
	DisplayName = "Fallen (Legacy)",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Survival (Legacy)",
	HideFromLogbook = true
}