local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GameState = require(game.ReplicatedStorage.Shared.Modules.GameState)

local SphereGlobe = { maid = nil, map = nil }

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

function SphereGlobe:rewind()
	local innerParticleDome = self.map.InnerParticleDome

	local linear = Enum.EasingStyle.Linear
	local inOut = Enum.EasingDirection.InOut
	local total = 0
	local transparency = innerParticleDome.Transparency

	if connections[innerParticleDome] then
		connections[innerParticleDome]:Disconnect()
	end

	local v = 1
	local v2 = "Transparency"
	local v3 = 1
	connections[innerParticleDome] = RunService.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale / v

		local value = TweenService:GetValue(total, linear, inOut)

		innerParticleDome[v2] = lerp(transparency, v3, value) -- inferred equivalent call

		if value >= 1 then
			connections[innerParticleDome]:Disconnect()
		end
	end)

	if self._spinConnection then
		self._spinConnection:Disconnect()
	end

	if self._ambientColor and self._outdoorAmbientColor then
		Lighting.Ambient = self._ambientColor
		Lighting.OutdoorAmbient = self._outdoorAmbientColor
	end
end

function SphereGlobe:start()
	local total = 0

	local innerParticleDome = self.map.InnerParticleDome

	local linear = Enum.EasingStyle.Linear
	local inOut = Enum.EasingDirection.InOut
	local total2 = 0
	local transparency = innerParticleDome.Transparency

	if connections[innerParticleDome] then
		connections[innerParticleDome]:Disconnect()
	end

	local v = 30
	local v2 = "Transparency"
	local v3 = 0
	connections[innerParticleDome] = RunService.RenderStepped:Connect(function(dt)
		total2 += dt * GameState.TimeScale / v

		local value = TweenService:GetValue(total2, linear, inOut)

		innerParticleDome[v2] = lerp(transparency, v3, value) -- inferred equivalent call

		if value >= 1 then
			connections[innerParticleDome]:Disconnect()
		end
	end)

	self._ambientColor = Lighting.Ambient
	self._outdoorAmbientColor = Lighting.OutdoorAmbient

	self._spinConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt * GameState.TimeScale / 30

		if total < 1 then
			Lighting.Ambient = Lighting.Ambient:Lerp(Color3.fromRGB(90, 90, 90), total)

			Lighting.OutdoorAmbient = Lighting.OutdoorAmbient:Lerp(Color3.fromRGB(189, 189, 189), total)
		end

		self.map.InnerParticleDome.CFrame = self.map.InnerParticleDome.CFrame * CFrame.Angles(0, math.rad(dt * 90 * GameState.TimeScale), 0)
	end)
end

return SphereGlobe