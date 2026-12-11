local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "The Hunt (Easy)",
	DisplayName = "Egg Hunt 2024",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Event,
	Category = "Events (2024)",
	SandboxDisabled = true
}