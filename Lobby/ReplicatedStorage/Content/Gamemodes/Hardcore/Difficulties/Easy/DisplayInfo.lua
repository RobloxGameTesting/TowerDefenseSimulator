local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Hardcore",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Evergreen,
	Category = "Hardcore"
}