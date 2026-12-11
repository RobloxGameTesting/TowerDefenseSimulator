local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Trial",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Survival"
}