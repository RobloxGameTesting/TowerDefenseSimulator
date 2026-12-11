local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Duck Event (Easy)",
	DisplayName = "Duck Event",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Event,
	Category = "Events (2025)",
	SandboxDisabled = true
}