local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "The Solar Servants were two of the Queen’s personal guards, sworn to stand at her side and protect her from any danger. On the night the castle burned, they did not expect that danger to be her son. Penumbras used his magic to slay them both as he hunted his parents through the halls, and they fell still guarding her door. Nothing of who they were survived the corruption except their duty, and they keep it for Umbra now, the girl their Queen had marked for death.",
	Scale = 1.25,
	Speed = 2,
	MaxHealth = 90000,
	HealthPerDifficulty = { Act4 = 90000, Act4Easy = 40000 },
	Reward = { Act4 = 85000, Act4Easy = 55000 },
	InitialCooldown = 5,
	Range = 10,
	AttackRadius = 12,
	HitOffset = 3,
	StunTime = 4,
	UnitDamage = 500,
	Cooldown = 12,
	ShockwaveAmount = 5,
	ShockwaveOffset = 10,
	ShockwaveDelay = 2,
	Attributes = {
		Enum2.Modifier.FireImmune,
		Enum2.Modifier.Aggro,
		Enum2.Modifier.Blessed,
		Enum2.Modifier.Boss
	}
}