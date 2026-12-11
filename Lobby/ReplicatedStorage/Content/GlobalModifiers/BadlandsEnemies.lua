local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local random = Random.new()

return {
	displayName = "Badlands",
	description = "Mobs are replaced with western variants.",
	icon = 10044911963,
	rewardMultiplier = 0.2,
	onEnableClient = function(p, _, _)
		local music = workspace:WaitForChild("Music")

		local v = {}
		local v2 = nil
		local v3 = ""

		for _, v4 in pairs({ 10981954022, 10981954769, 10981955568 }) do
			local sound = Instance.new("Sound")
			sound.SoundId = "rbxassetid://" .. v4
			sound.Volume = 0.5
			sound.Parent = workspace
			sound.SoundGroup = SoundService.Music

			table.insert(v, sound)
		end

		local function shuffleSound()
			local v4 = v[random:NextInteger(1, #v)]

			while v4 == v2 do
				v4 = v[random:NextInteger(1, #v)]
			end

			v2 = v4

			return v4
		end

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.OnNextWave,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, p2)
				if p2 % 10 ~= 0 and p2 ~= 1 then
					return p2
				end

				if music.Value ~= "" then
					v3 = music.Value
					music.Value = ""
				end

				local v4 = shuffleSound()
				v4:Play()
				task.wait(v4.TimeLength * 1.5)

				if music.Value == "" then
					music.Value = v3
				end

				v3 = ""

				return p2
			end
		))
	end
}