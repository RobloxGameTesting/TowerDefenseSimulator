local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	StoreData = { Owner = nil, Interactable = false, Target = Vector3.new(0, 0, 0) },
	Radius = 13,
	MaxLength = 100,
	Target = "Narrator",
	SnapRange = 20
}