local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Polluted Wasteland",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Special"
}