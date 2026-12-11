local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "PlsDonate Hard",
	DisplayName = "Pls Donate",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Event,
	Category = "Events"
}