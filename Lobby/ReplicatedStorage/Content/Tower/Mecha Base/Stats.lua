local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 7610093373,
					Title = "ROCKET MECHA",
					Cost = 1200,
					Stats = {
						Attributes = { UnitToSend = "Mark1Rocket", SpawnTime = 30 },
						Extras = { "Ban Tyler from tds" }
					}
				},
				{
					Image = 7610093373,
					Title = "EPIC MECHA",
					Cost = 2000,
					Stats = {
						Attributes = { UnitToSend = "Mark2" },
						Extras = { "Hello" }
					}
				},
				{
					Image = 7610093373,
					Title = "SIGMA MECHA",
					Cost = 4000,
					Stats = {
						Attributes = { UnitToSend = "Mark3" },
						Extras = { "Sigma mode online" }
					}
				},
				{
					Image = 7610093373,
					Title = "OMEGA MECHA",
					Cost = 8000,
					Stats = {
						Attributes = { UnitToSend = "Mark4" },
						Extras = { "Mikey Boss" }
					}
				},
				{
					Image = 7610093373,
					Title = "Z.O.D. MACHINE",
					Cost = 80000,
					Stats = {
						Attributes = { UnitToSend = "Mark5" },
						Extras = {
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin",
							"Spectin"
						}
					}
				}
			},
			Defaults = {
				Limit = 3,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false
				},
				Attributes = { UnitToSend = "Mark1", SpawnTime = 45 },
				Price = 6000,
				Range = 3,
				Cooldown = 0.5,
				Damage = 0
			}
		}
	},
	Properties = {
		DisplayName = "Sigma Base 🗿",
		Description = "Sigma tower for real sigmas. Deploys sigmas that destroy enemies. Watch out",
		Role = Enum2.TowerRole.Defense,
		Class = Enum2.TowerType.Ground,
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, -0.7853981633974483, 0),
			TowerOffset = Vector3.new(0, 0.5, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883292239,
			Thumbnail = 0
		},
		BoundarySize = 2.25,
		Height = 0,
		Level = 50,
		Category = Enum2.TowerCategory.Exclusive,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}