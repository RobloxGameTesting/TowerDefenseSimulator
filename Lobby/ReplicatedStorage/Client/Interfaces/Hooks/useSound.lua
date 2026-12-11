local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local Sound

if RunService:IsRunning() then
	Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
else
	Sound = nil
end

local function useSound(p: string, flag: boolean?)
	local v = React.useMemo(function()
		if not Sound then
			return nil
		end

		local sound = Sound(p)

		if not sound then
			warn(`Sound not found: {p}`)
		end

		return sound
	end, { p })

	local v2 = React.useCallback(function()
		if v then
			warn(v)
			v:Stop()
		end
	end, { v })

	return React.useCallback(function(p2)
		if v then
			v:Play(flag, p2)
		end
	end, { v, flag }), v2
end

return useSound