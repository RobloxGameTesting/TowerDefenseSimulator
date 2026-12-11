local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Fallen",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Survival"
}