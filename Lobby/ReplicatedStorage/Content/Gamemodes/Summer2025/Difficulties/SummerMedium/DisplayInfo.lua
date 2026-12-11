local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Summer Event (Medium)",
	DisplayName = "Summer 2025",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Hidden,
	Category = "Events (2025)",
	SandboxDisabled = true
}