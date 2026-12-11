local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "The Classic",
	DisplayName = "The Classic",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Event,
	Category = "Events (2024)",
	SandboxDisabled = true
}