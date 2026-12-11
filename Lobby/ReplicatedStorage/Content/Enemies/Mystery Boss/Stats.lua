local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Price = 100,
	Speed = 3,
	MaxHealth = 80,
	DiffScale = { Normal = 75, Insane = 150, Hardcore = 200, Hard = 100 },
	Attributes = {}
}