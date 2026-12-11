local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Easy",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Survival"
}