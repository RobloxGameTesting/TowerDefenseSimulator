local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Molten",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Survival"
}