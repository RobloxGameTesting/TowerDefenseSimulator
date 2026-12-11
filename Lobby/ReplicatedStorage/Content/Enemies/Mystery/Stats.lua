local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Price = 100,
	Speed = 4,
	MaxHealth = 10,
	DiffScale = { Normal = 10, Insane = 20, Hardcore = 20, Hard = 15 },
	Attributes = {}
}