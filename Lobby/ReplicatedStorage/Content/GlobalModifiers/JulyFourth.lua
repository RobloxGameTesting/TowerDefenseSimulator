local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local random = Random.new()

return {
	displayName = "Fireworks",
	description = "Happy Fourth of July!",
	icon = 10044810289,
	onEnableClient = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, instance)
				local sound = Instance.new("Sound")
				sound.SoundId = "rbxassetid://269146157"
				sound.PlayOnRemove = true
				sound.PlaybackSpeed = random:NextNumber(0.8, 1.2)
				sound.Parent = instance.PrimaryPart

				local misc = ReplicatedStorage.Assets.Effects.Misc
				local children = misc.Firework:GetChildren()

				instance:EquipHat(misc.UncleSamHat, true)

				for _, child in ipairs(children) do
					local clone = child:Clone()
					clone.Parent = instance.Effect.MainAttachment
					table.insert(instance.Particles, clone)
				end

				return instance
			end
		))
	end
}