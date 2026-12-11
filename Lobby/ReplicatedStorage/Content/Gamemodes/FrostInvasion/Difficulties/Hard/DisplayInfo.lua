local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Frost Invasion (Hard)",
	DisplayName = "Frost Invasion",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Event,
	Category = "Events (2025)",
	SandboxDisabled = true
}