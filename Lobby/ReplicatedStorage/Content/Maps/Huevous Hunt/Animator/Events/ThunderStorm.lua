local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local ThunderStorm = { map = nil, maid = nil, data = {} }

local v = { Color3.fromRGB(0, 170, 255), Color3.fromRGB(160, 76, 255) }

local random = Random.new()
local renderSteppedConnection = nil

local function lerp(p, p2, value) -- 3 equivalent calls inferred from this helper
	return p + (p2 - p) * value
end

local function tween(p, p2, p3, p4, p5, p6)
	local total = 0
	local v2 = p2[p3]

	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
	end

	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale / p

		local value = TweenService:GetValue(total, p5, p6)

		p2[p3] = lerp(v2, p4, value) -- inferred equivalent call

		if value >= 1 then
			renderSteppedConnection:Disconnect()
		end
	end)
end

local function ShootLighting()
	local v2 = ThunderStorm.map:GetExtentsSize() / 2
	local position = ThunderStorm.map:GetBoundingBox().Position

	local x = position.X
	local z = position.Z

	local vector3 = Vector3.new(x + random:NextNumber(-v2.X, v2.X), 200, z + random:NextNumber(-v2.Z, v2.Z))

	local raycastResult = workspace:Raycast(vector3, -Vector3.new(0, 210, 0))

	if not raycastResult then
		return
	end

	local v3 = raycastResult.Position + Vector3.new(random:NextNumber(-4, 4), 0, random:NextNumber(-4, 4))

	Laser:Lightning({
		Color = v[math.random(1, #v)],
		Start = vector3,
		End = v3,
		Lifetime = 0.8,
		Offset = Random.new():NextNumber(4, 8),
		minWidth = 0.1,
		maxWidth = 2,
		Bursts = 1
	})

	EmitterManager.Emit("EnergyExplosion", CFrame.new(v3), 6)
end

function ThunderStorm:rewind()
	local clouds = workspace.Terrain:FindFirstChild("Clouds")

	if clouds then
		local quad = Enum.EasingStyle.Quad
		local inOut = Enum.EasingDirection.InOut
		local total = 0
		local cover = clouds.Cover

		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
		end

		local v2 = 3
		local v3 = "Cover"
		local v4 = 0
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			total += dt * GameState.TimeScale / v2

			local value = TweenService:GetValue(total, quad, inOut)

			clouds[v3] = lerp(cover, v4, value) -- inferred equivalent call

			if value >= 1 then
				renderSteppedConnection:Disconnect()
			end
		end)

		task.delay(3, function()
			clouds:Destroy()
		end)
	end

	if self._thread then
		task.cancel(self._thread)
	end
end

function ThunderStorm:start()
	local clouds = Instance.new("Clouds")
	clouds.Density = 0.11
	clouds.Color = Color3.fromRGB(4, 13, 37)
	clouds.Cover = 0

	clouds.Parent = workspace.Terrain

	local quad = Enum.EasingStyle.Quad
	local inOut = Enum.EasingDirection.InOut
	local total = 0
	local cover = clouds.Cover

	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
	end

	local v2 = 3
	local v3 = "Cover"
	local v4 = 0.9
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale / v2

		local value = TweenService:GetValue(total, quad, inOut)

		clouds[v3] = lerp(cover, v4, value) -- inferred equivalent call

		if value >= 1 then
			renderSteppedConnection:Disconnect()
		end
	end)

	self._thread = task.spawn(function()
		TimescaleUtilities.Wait(3)

		while true do
			ShootLighting()
			TimescaleUtilities.Wait(random:NextNumber(0.1, 1))
		end
	end)
end

return ThunderStorm