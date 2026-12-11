local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local random = Random.new()

return {
	displayName = "Birthday",
	description = "Confetti.. EVERYWHERE.",
	icon = 10044810289,
	onEnableClient = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, instance)
				local misc = ReplicatedStorage.Assets.Effects.Misc
				local children = misc.Confetti:GetChildren()

				local sound = Instance.new("Sound")
				sound.SoundId = "rbxassetid://5759274072"
				sound.PlayOnRemove = true
				sound.PlaybackSpeed = random:NextNumber(0.8, 1.2)
				sound.Parent = instance.PrimaryPart

				instance:EquipHat(misc.PartyHat, true)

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