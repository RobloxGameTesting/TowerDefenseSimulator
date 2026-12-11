local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Penumbras",
	Description = [[
Penumbras was Umbra’s head knight, and no one in her army was more loyal. Few ever learned that he had been born a prince, or that his royal line carried a secret his family spent generations hiding.

He fell defending Umbra once on the outskirts of her tower. He remembers it clearly, and he cannot understand why he is standing again. He fights for her still, but the path he is on leads him through the start of their memories. Somewhere beneath it all lies a promise he made to her, and something he never found the chance to say.

When Lord Exo corrupted Umbra inside the God Cube, the damage was not immediately apparent. Power on that scale takes time to settle. Over a handful of hours, it sank deep enough that her humanity gradually slipped away, and she turned on the one who adored her most.

Before the corruption took her completely, the question between them had been where they could escape to and live out the rest of their lives. But that no longer satisfied Umbra. In her eyes, the ones who had caused her agony needed to die, and she ordered him to follow her. Staring at the monster she had become, Penumbras refused. So she made the choice for him.

The tower he climbs slowly uncovers moments from their past. Inside it, the haunting history once buried under Lord Exo’s control has come to light, and the torment with it.

Deeper in, the tower took him back to the fall of his kingdom. There he faced his old mentor, whose spirit had been raised among the dead and made to serve in Umbra’s army. As he fought a teacher consumed by resentment, he could not help but thank him. Penumbras knew the only way to give him peace was to free him from his suffering.

The secret his family kept was the only protection his parents could give him. They tried to hide his magic until he could learn to control it, and it was the Queen who let him beyond the castle walls. In truth, she adored him. But as a child, he could not grasp the danger he was in. Penumbras saw only a prison, and a people who feared him for reasons he never understood.

When he cornered his parents as the castle burned around them, their final words to him were simply “Forgive us.”

Now, at the top of a stairway, beneath an old tree, sits the bench where he and Umbra used to meet.

It was beneath that tree that Umbra once asked him if he would come find her if she ever ran away, and he promised he would. Though, he was captured before he could keep that promise, and when she returned, she was no longer the girl who had asked.

When the eclipse reached its peak, the gate opened, and the team could no longer hold out the fight. That was when he found her bow lying beside him. The pieces he had gathered throughout the tower held the humanity she had hidden for him, and it empowered his arrow. With it, he kept the promise he made beneath the tree. The crown shattered, and without the power that held him together, Penumbras faded away with Umbra.

Only Dispatcher saw him one last time, standing beside Umbra’s spirit, at peace. Somewhere beneath it all, there had always been a promise he made to her, and something he never found the chance to say. In the end, he kept one and said the other.]],
	Scale = 1.1,
	Speed = 1.35,
	MaxHealth = 30000,
	DeathDuration = 4,
	HealthPerDifficulty = { Act1 = 30000, Act1Easy = 15000 },
	AttackCooldown = 5,
	Reward = { Act1 = 90000, Act1Easy = 45000 },
	RewardThreshold = 0.03125,
	Moveset = {
		SummoningEclipse = {
			Cooldown = 50,
			AttackDuration = 3.5,
			MovementLockDuration = 3.75,
			SpawnPools = {
				{
					{ enemy = "Lunar Titan", amount = 2 }
				}
			},
			Modifiers = { nil }
		},
		ShardToss = {
			Cooldown = 32.5,
			Range = 20,
			ChainedTargets = 3,
			RandomOffsetMultiplier = 10,
			ChainDuration = 6,
			MovementLockDuration = 3,
			RangeDebuff = 20,
			RingRadiusRange = 10,
			ProjectileData = {
				LaunchDelay = 0.75,
				Gravity = -0.9,
				Velocity = 3.7,
				DtMultiplier = 6,
				RotationFunction = function(_, p, p2)
					return CFrame.lookAt(p2, p).Rotation
				end
			},
			OriginOffset = Vector3.new(0, 0, 0)
		},
		RainOfCrystals = {
			Cooldown = 40,
			Range = 60,
			AOEMoveSpeed = 10,
			AOEDirectionRange = 50,
			AOERadius = 7.5,
			AOEProjectileSpread = 10,
			AOEProjectileHeightOffset = 15,
			AOEUnitDamage = 75,
			AOEStunDuration = 3
		}
	}
}