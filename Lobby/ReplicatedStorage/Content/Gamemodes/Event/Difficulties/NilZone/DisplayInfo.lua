local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Name = "Null Zone",
	DisplayName = "Null Zone",
	GamemodeType = require(ReplicatedStorage.Shared.Modules.Enum).GamemodeType.Event,
	Category = "Halloween Event (2025)",
	SandboxDisabled = true
}