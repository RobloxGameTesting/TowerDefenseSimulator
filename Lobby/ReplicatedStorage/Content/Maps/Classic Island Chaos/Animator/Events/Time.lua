local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GameState = require(game.ReplicatedStorage.Shared.Modules.GameState)

local Time = { _defaultTime = Lighting.ClockTime }

local connections = {}

local function lerp(p, p2, value) -- 3 equivalent calls inferred from this helper
	return p + (p2 - p) * value
end

local function tween(p, p2, p3, p4, p5, p6)
	local total = 0
	local v = p2[p3]

	if connections[p2] then
		connections[p2]:Disconnect()
	end

	connections[p2] = RunService.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale / p

		local value = TweenService:GetValue(total, p5, p6)

		p2[p3] = lerp(v, p4, value) -- inferred equivalent call

		if value >= 1 then
			connections[p2]:Disconnect()
		end
	end)
end

function Time:rewind()
	local v = Lighting

	local defaultTime = self._defaultTime
	local sine = Enum.EasingStyle.Sine
	local inOut = Enum.EasingDirection.InOut
	local total = 0
	local clockTime = v.ClockTime

	if connections[v] then
		connections[v]:Disconnect()
	end

	local v2 = 2
	local v3 = "ClockTime"
	connections[v] = RunService.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale / v2

		local value = TweenService:GetValue(total, sine, inOut)

		v[v3] = lerp(clockTime, defaultTime, value) -- inferred equivalent call

		if value >= 1 then
			connections[v]:Disconnect()
		end
	end)
end

function Time.start(_)
	local v = Lighting
	local linear = Enum.EasingStyle.Linear
	local inOut = Enum.EasingDirection.InOut
	local total = 0
	local clockTime = v.ClockTime

	if connections[v] then
		connections[v]:Disconnect()
	end

	local v2 = 25
	local v3 = "ClockTime"
	local v4 = 17.8
	connections[v] = RunService.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale / v2

		local value = TweenService:GetValue(total, linear, inOut)

		v[v3] = lerp(clockTime, v4, value) -- inferred equivalent call

		if value >= 1 then
			connections[v]:Disconnect()
		end
	end)
end

return Time