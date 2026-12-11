local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "PVP (Intermediate)",
	DisplayName = "PVP",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "PVP"
}