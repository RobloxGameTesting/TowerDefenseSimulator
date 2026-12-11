local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Golden",
	DisplayName = "Golden",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Survival (Legacy)",
	HideFromLogbook = true
}