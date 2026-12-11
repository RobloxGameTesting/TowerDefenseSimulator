local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Krampus' Revenge",
	DisplayName = "Winter",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Event,
	Category = "Events (2023)",
	SandboxDisabled = true
}