local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 113918271734207,
					Stats = {
						Attributes = {
							["Detection Buff Duration"] = 20,
							["Firework Damage"] = 12,
							["Firework Radius"] = 1,
							["Firework Burn Damage"] = 3,
							["Firework Burn Duration"] = 5,
							["Firework Burn Tick Rate"] = 0.5,
							["Firework Chance Percentage Cap"] = 0.6
						},
						Range = 10,
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Detection Grant</b></font>",
							Header = "Detection Grant Upgrade",
							Content = {
								{ Text = "Detection Buff Duration: 10 -> 20 Seconds" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Fireworks</b></font>",
							Header = "Firework Upgrade",
							Content = {
								{ Text = "Firework Burn Damage: 2 -> 3" },
								{ Text = "Firework Added Damage: 6 -> 12" },
								{ Text = "Increased Chance to Trigger Firework Shot" }
							}
						}
					},
					Title = "Pyrotechnics",
					Cost = 2000
				},
				{
					Image = 102159060729309,
					Stats = {
						Attributes = {
							["Detection Buff Duration"] = 30,
							["Firework Damage"] = 24,
							["Firework Radius"] = 2,
							["Firework Burn Damage"] = 3,
							["Firework Burn Duration"] = 5,
							["Firework Burn Tick Rate"] = 0.25,
							["Firework Chance Percentage Cap"] = 0.7
						},
						Range = 11,
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Detection Grant</b></font>",
							Header = "Detection Grant Upgrade",
							Content = {
								{ Text = "Detection Buff Duration: 20 -> 30 Seconds" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Fireworks</b></font>",
							Header = "Firework Upgrade",
							Content = {
								{ Text = "Firework Burn Tick Rate: 0.5 -> 0.25" },
								{ Text = "Firework Added Damage: 12 -> 24" },
								{ Text = "Firework Shot Radius: 1 -> 2" },
								{ Text = "Increased Chance to Trigger Firework Shot" }
							}
						}
					},
					Title = "Bigger Boom",
					Cost = 6500
				},
				{
					Image = 76789690706169,
					Stats = {
						Attributes = {
							["Detection Buff Duration"] = 30,
							["Firework Damage"] = 35,
							["Firework Radius"] = 2,
							["Firework Burn Damage"] = 5,
							["Firework Burn Duration"] = 5,
							["Firework Burn Tick Rate"] = 0.25,
							["Firework Chance Percentage Cap"] = 0.8
						},
						Range = 11,
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Fireworks</b></font>",
							Header = "Firework Upgrade",
							Content = {
								{ Text = "Firework Burn Damage: 3 -> 5" },
								{ Text = "Firework Added Damage: 24 -> 35" },
								{ Text = "Increased Chance to Trigger Firework Shot" }
							}
						}
					},
					Title = "Light the Sky",
					Cost = 12000
				},
				{
					Image = 83889465749773,
					Stats = {
						Attributes = {
							["Detection Buff Duration"] = 60,
							["Firework Damage"] = 55,
							["Firework Radius"] = 3,
							["Firework Burn Damage"] = 9,
							["Firework Burn Duration"] = 5,
							["Firework Burn Tick Rate"] = 0.25,
							["Firework Chance Percentage Cap"] = 1
						},
						Range = 12,
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Detection Grant</b></font>",
							Header = "Detection Grant Upgrade",
							Content = {
								{ Text = "Detection Buff Duration: 30 -> 60 Seconds" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Fireworks</b></font>",
							Header = "Firework Upgrade",
							Content = {
								{ Text = "Firework Burn Damage: 5 -> 9" },
								{ Text = "Firework Added Damage: 35 -> 55" },
								{ Text = "Firework Shot Radius: 2 -> 3" },
								{ Text = "Increased Chance to Trigger Firework Shot" }
							}
						}
					},
					Title = "The Finale",
					Cost = 22000
				}
			},
			Defaults = {
				Attributes = {
					["Detection Buff Duration"] = 10,
					["Firework Damage"] = 6,
					["Firework Radius"] = 1,
					["Firework Burn Damage"] = 2,
					["Firework Burn Duration"] = 5,
					["Firework Burn Tick Rate"] = 0.5,
					["Firework Chance Percentage Cap"] = 0.5
				},
				Price = 1500,
				Range = 10,
				Limit = 1,
				HideTargetingMode = true
			}
		}
	},
	Properties = {
		Description = "A firework tech who supports the team by giving them hidden detection and grants chance for towers to shoot a firework",
		Role = Enum2.TowerRole.Support,
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Inventor = { Icon = 120729210272262, Rarity = Enum2.SkinRarity.Rare },
			["2026"] = { Icon = 4056868908, Rarity = Enum2.SkinRarity.Rare }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(-0.5, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 113647654122910,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Exclusive,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}