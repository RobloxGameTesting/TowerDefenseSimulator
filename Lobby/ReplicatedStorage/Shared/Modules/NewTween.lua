local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GameState = require(game.ReplicatedStorage.Shared.Modules.GameState)
local TimeField = require(game.ReplicatedStorage.Shared.Modules.TimeField)
local heartbeat = RunService:IsServer() and RunService.Heartbeat or RunService.RenderStepped

local isClient = RunService:IsClient()

local v = {}

heartbeat:Connect(function(p)
	local v2 = isClient and TimeField.hasFields()

	for k, v3 in v do
		local v4 = p / v3.tweeninfo.Time * GameState.TimeScale

		if v2 and typeof(k) == "Instance" then
			v4 *= TimeField.scaleFor(k)
		end

		v[k].elasped += v4
		local v5 = TweenService:GetValue(v[k].elasped, v3.tweeninfo.EasingStyle, v3.tweeninfo.EasingDirection)

		if v5 >= 1 then
			v5 = 1
			v[k] = nil

			if v3.onFinish then
				v3.onFinish()
			end
		end

		if k.Parent then
			v3.callback(v5)
		else
			v[k] = nil
			break
		end
	end
end)

return function(p, tweeninfo, callback, onFinish)
	if v[p] then
		v[p] = nil
	end

	v[p] = { elasped = 0, callback = callback, onFinish = onFinish, tweeninfo = tweeninfo }
end