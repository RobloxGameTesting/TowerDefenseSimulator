local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "NilZone2",
	DisplayName = "Nil Zone",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Event,
	Category = "Halloween Event (2026)",
	SandboxDisabled = true,
	DisableLogbookSpawning = true,
	HideFromLogbook = true
}