local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "PVP (Easy)",
	DisplayName = "PVP",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "PVP"
}