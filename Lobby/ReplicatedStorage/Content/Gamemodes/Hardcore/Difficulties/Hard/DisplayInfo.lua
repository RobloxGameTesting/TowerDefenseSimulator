local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Voidcore",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Hardcore"
}