local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Casual",
	DisplayName = "Baby",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Hidden,
	Category = "HIDDEN"
}