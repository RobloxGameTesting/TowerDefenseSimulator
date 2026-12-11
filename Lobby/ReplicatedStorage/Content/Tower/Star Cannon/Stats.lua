local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)

local function starCannonAbilities(debounce: number)
	return {
		{
			Name = "StarCannonAbility",
			DisplayName = "Fire Star Cannon",
			Description = "Fires a celestial blast from the Star Cannon, dealing the current charge's worth of damage.",
			Level = 0,
			Icon = 86762674856441,
			Debounce = debounce,
			InitialCooldown = 0,
			Price = 0
		}
	}
end

local default = {
	Defaults = {
		Price = 20210,
		Limit = 1,
		Range = 90,
		BaseDamage = 200,
		MaxDamage = 4000,
		MaxCharge = 30,
		WindupTime = 1.5,
		ExplosionRadius = 2.5,
		MaxHits = 3,
		StunTime = 0,
		BatterySpawnRate = 10,
		BatteryTimeBonus = 2,
		RebootTime = 7.5,
		Detections = {
			[Enum2.StatusEffect.FlyingDetection] = true,
			[Enum2.StatusEffect.LeadDetection] = true,
			StunImmune = true,
			FreezeImmune = true
		},
		Attributes = { Charge = 0 },
		Abilities = starCannonAbilities(7.5)
	},
	Upgrades = 0
}

local v = {
	Title = "Eclipsed Crew",
	Image = 103038997645888,
	Cost = 29001,
	Stats = {
		Range = 90,
		BaseDamage = 500,
		MaxDamage = 15000,
		MaxCharge = 45,
		ExplosionRadius = 3,
		MaxHits = 3,
		StunTime = 2,
		BatterySpawnRate = 15,
		BatteryTimeBonus = 2,
		RebootTime = 10,
		Abilities = starCannonAbilities(10)
	},
	Tooltips = {
		{
			ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Celestial Shot</b></font>",
			Content = {
				{ Text = "Base Damage: 300 > 500" },
				{ Text = "Max Damage: 5500 > 15000" },
				{ Text = "Max Charge Time: 30s > 45s" },
				{ Text = "Stun Time: 1s > 2s" },
				{ Text = "Battery Spawn Rate: 10% > 15%" },
				{ Text = "Reboot Time: 7.5s > 10s" }
			}
		}
	},
	Abilities = starCannonAbilities(10)
}

local stats = {
	Range = 90,
	BaseDamage = 2000,
	MaxDamage = 45000,
	MaxCharge = 60,
	ExplosionRadius = 3,
	MaxHits = 3,
	StunTime = 4,
	BatterySpawnRate = 15,
	BatteryTimeBonus = 2,
	RebootTime = 10,
	Abilities = starCannonAbilities(7.5),
	Detections = 0
}

local hiddenDetectionSet = { [Enum2.StatusEffect.HiddenDetection] = true }
stats.Detections = hiddenDetectionSet
default.Upgrades = {
	{
		Title = "Solar-Flare Batteries",
		Image = 122903694877566,
		Cost = 9001,
		Stats = {
			Range = 90,
			BaseDamage = 300,
			MaxDamage = 5500,
			MaxCharge = 30,
			ExplosionRadius = 2.5,
			MaxHits = 3,
			StunTime = 1,
			BatterySpawnRate = 10,
			BatteryTimeBonus = 2,
			RebootTime = 7.5
		},
		Tooltips = {
			{
				ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Celestial Shot</b></font>",
				Content = {
					{ Text = "Base Damage: 200 > 300" },
					{ Text = "Max Damage: 4000 > 5500" },
					{ Text = "Now stuns enemies on hit at max charge." },
					{ Text = "Stun Time: 1s" }
				}
			}
		}
	},
	v,
	{
		Title = "Lunar Charges",
		Image = 94543362177801,
		Cost = 80000,
		Stats = stats,
		Tooltips = {
			{
				ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Celestial Shot</b></font>",
				Content = {
					{ Text = "Base Damage: 500 > 2000" },
					{ Text = "Max Damage: 15000 > 45000" },
					{ Text = "Max Charge Time: 45s > 60s" },
					{ Text = "Stun Time: 2s > 4s" }
				}
			}
		}
	},
	{
		Title = "Shot of the Century",
		Image = 135574089359027,
		Cost = 240000,
		Stats = {
			Range = 90,
			BaseDamage = 5000,
			MaxDamage = 140000,
			MaxCharge = 70,
			ExplosionRadius = 5,
			MaxHits = 6,
			StunTime = 4,
			BossStunTime = 4,
			BatterySpawnRate = 15,
			BatteryTimeBonus = 2,
			RebootTime = 10,
			Abilities = starCannonAbilities(10)
		},
		Tooltips = {
			{
				ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Celestial Shot</b></font>",
				Content = {
					{ Text = "Base Damage: 2000 > 5000" },
					{ Text = "Max Damage: 45000 > 140000" },
					{ Text = "Max Charge Time: 60s > 70s" },
					{ Text = "Now stuns bosses at max charge." },
					{ Text = "Boss Stun Time: 4s" }
				}
			}
		}
	}
}
return {
	Stats = { Default = default },
	Properties = {
		DPS_Display = {
			["Full-charge DPS (est.)"] = {
				Calculate = TowerDPS.StarCannon,
				Tooltip = function(p, p2)
					return {
						Header = "Full-charge DPS (est.)",
						Subject = string.format(
							"Damage per fully charged shot: %.2f",
							TowerDPS.StarCannonFullChargeDamage(p, p2)
						),
						Content = {
							{ Text = "Per enemy hit, assuming each shot is fully charged." },
							{
								Text = "Includes natural charge time, firing windup, and base reboot time."
							},
							{ Text = "Includes the tower's current damage buff." },
							{
								Text = "Batteries and ability cooldown skills can increase actual DPS."
							},
							{ Text = "Stuns and delays before firing can reduce actual DPS." },
							{ Text = "Splash targets and time dilation are not included." }
						}
					}
				end
			}
		},
		Gamepass = { Id = 2060357235 },
		Description = "Succumb to the dark sun no more! Collect batteries to charge and unleash devastating celestial blasts, stunning enemies and bosses on impact at higher levels. Must be fired manually via ability!",
		Role = Enum2.TowerRole.Offense,
		Class = Enum2.TowerType.Cliff,
		SkinData = {},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, -2, -10),
			CameraOffset = CFrame.new(0, 0, 4),
			Icon = 114134096038917,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Exclusive,
		BoundarySize = 3,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}