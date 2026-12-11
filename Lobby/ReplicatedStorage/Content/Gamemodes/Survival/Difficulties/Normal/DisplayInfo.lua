local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Molten",
	DisplayName = "Molten (Legacy)",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Survival (Legacy)",
	HideFromLogbook = true
}