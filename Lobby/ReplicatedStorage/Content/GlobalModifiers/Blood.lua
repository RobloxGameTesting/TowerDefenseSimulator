local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local v = {
	[Enum.SavedQualitySetting.QualityLevel2] = 1,
	[Enum.SavedQualitySetting.QualityLevel3] = 1,
	[Enum.SavedQualitySetting.QualityLevel4] = 1,
	[Enum.SavedQualitySetting.QualityLevel5] = 2,
	[Enum.SavedQualitySetting.QualityLevel6] = 2,
	[Enum.SavedQualitySetting.QualityLevel7] = 2,
	[Enum.SavedQualitySetting.QualityLevel8] = 2,
	[Enum.SavedQualitySetting.QualityLevel9] = 2,
	[Enum.SavedQualitySetting.QualityLevel10] = 4,
	[Enum.SavedQualitySetting.Automatic] = 2,
	[Enum.SavedQualitySetting.QualityLevel1] = 0
}

return {
	displayName = "Blood",
	description = "It's actually pizza sauce!",
	icon = 11416875395,
	onEnableClient = function(p, _, _)
		local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, npc)
				if not npc then
					return nil
				end

				npc.OnDestroy:Connect(function()
					local UserGameSettings = UserSettings():GetService("UserGameSettings")

					local amount = v[UserGameSettings.SavedQualityLevel]

					if amount == 0 then
						return
					end

					EffectsController.BloodDrop({
						npc = npc,
						amount = amount,
						range = 10,
						dtMultiplier = 5,
						gravity = -4,
						velocity = NumberRange.new(1, 4),
						direction = Vector3.new(4, 0, 4)
					})
				end)

				return npc
			end,
			nil,
			99
		))
	end
}