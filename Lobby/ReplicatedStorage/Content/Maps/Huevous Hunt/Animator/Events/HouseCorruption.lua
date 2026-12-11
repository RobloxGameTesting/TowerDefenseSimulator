local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GameState = require(game.ReplicatedStorage.Shared.Modules.GameState)

local HouseCorruption = { maid = nil, map = nil }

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

function HouseCorruption.rewind(p)
	for _, child in p.map.LightBeamEffect.Main:GetChildren() do
		child.Enabled = false
	end

	local pointLight = p.map.LightBeamEffect.Main.PointLight

	local sine = Enum.EasingStyle.Sine
	local inOut = Enum.EasingDirection.InOut
	local total = 0
	local brightness = pointLight.Brightness

	if connections[pointLight] then
		connections[pointLight]:Disconnect()
	end

	local v = 5
	local v2 = "Brightness"
	local v3 = 0
	connections[pointLight] = RunService.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale / v

		local value = TweenService:GetValue(total, sine, inOut)

		pointLight[v2] = lerp(brightness, v3, value) -- inferred equivalent call

		if value >= 1 then
			connections[pointLight]:Disconnect()
		end
	end)
end

function HouseCorruption.start(p)
	for _, child in p.map.LightBeamEffect.Main:GetChildren() do
		child.Enabled = true
	end

	local pointLight = p.map.LightBeamEffect.Main.PointLight

	local sine = Enum.EasingStyle.Sine
	local inOut = Enum.EasingDirection.InOut
	local total = 0
	local brightness = pointLight.Brightness

	if connections[pointLight] then
		connections[pointLight]:Disconnect()
	end

	local v = 5
	local v2 = "Brightness"
	local v3 = 7
	connections[pointLight] = RunService.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale / v

		local value = TweenService:GetValue(total, sine, inOut)

		pointLight[v2] = lerp(brightness, v3, value) -- inferred equivalent call

		if value >= 1 then
			connections[pointLight]:Disconnect()
		end
	end)
end

return HouseCorruption