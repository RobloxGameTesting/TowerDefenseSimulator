local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "The Umbra",
	Description = [[
Umbra was born an orphan, and for the majority of her life she grew up alone, traveling from one orphanage to the next. One day, she snuck out and headed to the next town over, closer to the castle that ruled over the area, where living conditions were said to be better than in the run-down squalor of the kingdom’s outer parts. There, she found a farm run by a widow who took her in.

She never had any magic of her own, nor did she know it existed, until one day in the woods beyond the castle when she saw the prince practicing the magic his family had spent generations hiding. From then on, they met in secret beneath an old tree at the top of a stairway on the outskirts of town. No one would visit there, and they would often leave notes for each other to meet, or letters for the other to find. That old tree is where their relationship bloomed.

Eventually, the secrecy and weight of what they had become led them to a crossroads. How were they supposed to move forward together, she asked herself, when they could not even be seen with one another? In an attempt to set things straight, Penumbras ran to the castle. That would be her undoing.

The Queen could not risk a witness to her son’s secret. Magic was forbidden, and with no choice but to protect her family and its name, she branded Umbra a witch to keep her quiet. Umbra was marked for death, and the knights were sent to hunt her down. Penumbras escaped their arrest and ran to her so they could flee together, but he was captured soon after making sure she got away. Alone and on the run, she discovered the God Cube.

Inside, Lord Exo looked down upon her and found nothing but fragility, but he also sensed her determination. That driving force was the potential he saw. He gave her the power to serve him, making her a pawn in a plan he had already foreseen. Behind the scenes, the Narrator played his part, pushing them in the right direction.

Every domino fell where it needed to.

Within hours, her humanity began to slip away. In fear of losing herself, she hid what was left of it in a place only one person could find. Once her humanity had vanished, she came back for Penumbras, and when he refused to follow her, she made the choice for him.

Centuries later, in a fragment of history erased by the Rift Walker, TDS brought them both down.

Unfortunately, her role was not finished, and Lord Exo made sure she would fulfill it. He revived her by placing her crown on Dispatcher’s head, turning Dispatcher into her vessel. When she returned, her memories were scattered, and the tower was built from what was left of them.

At the top of the tower, as the eclipse reached its peak, she opened the gate to Paradise for Lord Exo. The humanity she had hidden away became the arrow, and using her bow, Penumbras shattered the crown he had made for her.

Being Umbra’s vessel left Dispatcher’s body permanently damaged. It is also the reason only she could see what followed. As the crown broke, Penumbras disappeared, and the spirits of Umbra and Penumbras appeared, together at peace. Where they once could not even be seen with one another, they now stood side by side, hand in hand. In the end, TDS had helped save them both, and they could finally have their happily ever after.]],
	MaxHealth = 1500000,
	HealthPerDifficulty = { Act4 = 1500000, Act4Easy = 750000 },
	Scale = 3.5,
	Speed = 1.5,
	InstaKillOnBaseHit = true,
	Attributes = {
		Enum2.Modifier.Boss,
		Enum2.Modifier.StunImmune,
		Enum2.Modifier.FreezeImmune,
		Enum2.Modifier.FireImmune
	},
	Reward = { Act4 = 400000, Act4Easy = 1000000 },
	RewardThreshold = 0.0125,
	Phase2Reward = { Act4 = 2000000 },
	DefeatedAnimations = {
		Act4 = { Id = 72156184533193, Length = 7.17 },
		Act4Easy = { Id = 117220950534185, Length = 9.33 }
	},
	PenumbraThrow = {
		Animation = 121636160860564,
		Hands = {
			{ Bone = "DEF_Left Arm", ReleaseTime = 0.87 },
			{ Bone = "DEF_Right Arm", ReleaseTime = 1 }
		},
		ImpactTime = 2,
		ExplosionLead = 1.1,
		ExplosionScale = 6
	},
	Phase2HealthMultiplier = 1.5,
	Phase2SpeedMultiplier = 0.825,
	Phase2DisabledDifficulties = { "Act4Easy" },
	Phase2Switch = {
		RiseTime = 8,
		RefillTime = 3,
		Duration = 14,
		RespawnPathDistance = 5,
		Cutscene = "Halloween2026Night4Cutscene2",
		Music = {
			Before = "2026 Halloween Night 4 Boss Phase 1",
			After = "2026 Halloween Night 4 Boss Phase 2"
		},
		CutsceneDelay = 0.5,
		Dialogue = {
			{
				Speaker = "Lord Exo",
				Flipped = true,
				Emotion = "Neutral",
				Text = "After all these years, I am finally here. You cannot stop me this time, Brother.",
				Duration = 11,
				Voice = 137308273484086
			},
			{
				Speaker = "Penumbras_NonCorrupted",
				Emotion = "Neutral",
				Text = "You may have her memories, but you are nothing like her.",
				Duration = 7,
				Voice = 106832324998039
			},
			{
				Speaker = "Umbra",
				Flipped = true,
				Emotion = "Neutral",
				Text = "Behind that brave face... I can sense your fear. It tastes so much sweeter now. Penumbras, you could've stood by me like you've always wanted. Why couldn't you remain the useful pawn you once were?",
				Duration = 22,
				Voice = 107191126741746
			},
			{
				Speaker = "Penumbras_NonCorrupted",
				Emotion = "Neutral",
				Text = "Because I made a promise to the one I loved.",
				Duration = 10,
				Voice = 132894192685123
			}
		},
		OpeningMove = "Darkest Hour",
		OpeningMoveDelay = 3
	},
	SoundEmitter = {
		RollOffMaxDistance = 300,
		RollOffMinDistance = 20,
		Volume = 1,
		RollOffMode = Enum.RollOffMode.LinearSquare
	},
	Sounds = {},
	Moveset = {
		["Super Nova"] = {
			Cooldown = 120,
			AttackCooldown = 5,
			Range = 1000000,
			RequiresTarget = false,
			Rest = 1,
			StarCount = 3,
			SpawnInterval = 10,
			ChargeTime = 3.5,
			ReleaseTime = 2.35,
			LaunchTime = 1.15,
			FormTime = 1.6,
			Radius = 6,
			DetonationTime = 45,
			DefuseTimes = { 7.5, 7.5, 10, 12 },
			UnitDamage = 500,
			StunDuration = 10,
			AllowedPhases = { 2 }
		},
		["Curse Of Night"] = {
			Cooldown = 45,
			Duration = 41,
			DebuffPercent = 25,
			StatusEffects = { Enum2.StatusEffect.Scared, Enum2.StatusEffect.Fatigue },
			Range = 300,
			MinRange = 10,
			TargetType = "Towers",
			AttackCooldown = 5,
			ReleaseTime = 1.5,
			CastTime = 2.1,
			Rest = 0.3,
			AOERadius = 9,
			SplineSpeed = 1.5,
			SplineDegree = 3,
			SplinePointCount = 8,
			SplineArcLengthSamples = 80,
			SplineMapTurns = 1.15,
			SplineAngleJitter = 0.25,
			SplineRadiusScaleRange = NumberRange.new(0.45, 0.9),
			TowerBias = 0.35,
			DirectionTurnSmoothness = 8,
			Amount = 3,
			AllowedPhases = { 2 }
		},
		["Shot of the Century"] = {
			Cooldown = 43,
			AttackCooldown = 5,
			FireRecovery = 3.4,
			InterruptedRecovery = 3.1,
			BaseDamagePercent = 0.4,
			ChargeTimeByPhase = { 20, 15 },
			InterruptFlag = "ShotOfTheCenturyInterrupted",
			DisabledDifficulties = { "Act4Easy" },
			ProjectileData = {
				LaunchDelay = 0.1,
				Gravity = -0.9,
				Velocity = 3.7,
				DtMultiplier = 6,
				OriginOffset = Vector3.new(0, 3, 0),
				RotationFunction = function(_, p, p2)
					return CFrame.lookAt(p2, p).Rotation
				end
			},
			AllowedPhases = { 1, 2 }
		},
		["Create Wormhole"] = {
			Cooldown = 60,
			AttackCooldown = 5,
			Rest = 0.9,
			PortalDistance = NumberRange.new(7, 7),
			PortalHeight = 4.8,
			PortalEnemy = "Wormhole",
			ProjectileData = {
				LaunchDelay = 2.3,
				Gravity = -0.9,
				Velocity = 3.7,
				DtMultiplier = 6,
				OriginOffset = Vector3.new(0, 3, 0),
				RotationFunction = function(_, p, p2)
					return CFrame.lookAt(p2, p).Rotation
				end
			},
			AllowedPhases = { 1, 2 }
		},
		["Weighted Chains"] = {
			Cooldown = 30,
			AttackCooldown = 5,
			Range = 45,
			MinRange = 20,
			TargetType = "Towers",
			RequiredTargetCount = 3,
			ChainedTargets = 3,
			RandomOffsetMultiplier = 3.5,
			ChainDuration = 20,
			RangeDebuff = 10,
			ProjectileData = {
				LaunchDelay = 0.75,
				Gravity = -0.9,
				Velocity = 3.7,
				DtMultiplier = 6,
				RotationFunction = function(_, p, p2)
					return CFrame.lookAt(p2, p).Rotation
				end
			},
			OriginOffset = Vector3.new(0, 0, 0),
			AllowedPhases = { 1 }
		},
		["Rain Of Arrows"] = {
			Cooldown = 25,
			AttackCooldown = 5,
			Range = 50,
			Rest = 1,
			AOEMoveSpeed = 5,
			AOEDirectionRange = 50,
			AOERadius = 12,
			AOEUnitDamage = 500,
			AOEStunDuration = 4,
			AOEMoveDelay = 0.75,
			AllowedPhases = { 1 }
		},
		["Moon Flurry"] = {
			Cooldown = 35,
			AttackCooldown = 5,
			Range = 70,
			MinRange = 8,
			Rest = 1,
			Duration = 2.33,
			ProjectileCount = 15,
			ExplosionRadius = 6,
			UnitDamage = 350,
			StunDuration = 5,
			ProjectileData = {
				LaunchDelay = 1.15,
				LaunchInterval = 0.05,
				Speed = 35,
				OriginOffset = Vector3.new(0, 6, 0)
			},
			AllowedPhases = { 2 }
		},
		["Darkest Hour"] = {
			Cooldown = 31.25,
			AttackCooldown = 5,
			Range = 500,
			MinRange = 8,
			RequiresTarget = false,
			Rest = 1,
			MaxUses = 4,
			StrikeCount = 12,
			WarningDuration = 3,
			AllowedPhases = { 2 }
		}
	}
}