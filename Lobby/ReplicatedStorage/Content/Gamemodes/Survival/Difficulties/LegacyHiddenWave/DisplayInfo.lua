local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Hidden Wave",
	DisplayName = "Hidden Wave (Legacy)",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Survival (Legacy)",
	HideFromLogbook = true
}