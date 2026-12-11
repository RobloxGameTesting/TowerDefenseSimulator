local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local Misc = ReplicatedStorage.Assets.Effects.Misc

local random = Random.new()

return {
	displayName = "Scuba Gear",
	description = "In the depths of the ocean.",
	icon = 10119865337,
	onEnableClient = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, instance)
				if not instance then
					return nil
				end

				instance:EquipHat(Misc.ScubaHelmet, true)
				local clone_2 = Misc.Bubbles.Particle:Clone()
				clone_2.Parent = instance.PrimaryPart

				local sound = Instance.new("Sound")
				sound.SoundId = "rbxassetid://5852470908"
				sound.Volume = 2
				sound.PlayOnRemove = true
				sound.PlaybackSpeed = random:NextNumber(0.8, 1.2)
				sound.Parent = instance.PrimaryPart

				local clone = Misc.BubblesDeath.Particle:Clone()
				clone.Parent = instance.Effect.MainAttachment
				table.insert(instance.Particles, clone)

				return instance
			end
		))
	end
}