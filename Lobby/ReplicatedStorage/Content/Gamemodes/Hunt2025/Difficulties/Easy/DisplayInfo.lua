local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "The Hunt: Mega Edition (Easy)",
	DisplayName = "Hunt 2025",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Event,
	Category = "Events (2025)",
	SandboxDisabled = true
}