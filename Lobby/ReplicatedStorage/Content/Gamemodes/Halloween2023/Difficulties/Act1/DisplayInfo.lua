local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Lunar Overture (Act 1)",
	DisplayName = "Halloween 2023",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Event,
	Category = "Events (2023)",
	SandboxDisabled = true
}