local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local v = {
	Density = 0.5,
	Color = Color3.fromRGB(230, 100, 239),
	Decay = Color3.fromRGB(74, 29, 100),
	Glare = 2.212,
	Haze = 2.12
}

local v2 = { Color3.fromRGB(255, 1, 255), Color3.fromRGB(160, 76, 255), Color3.fromRGB(255, 39, 140) }

local map = nil

local Atmosphere = Lighting:WaitForChild("Atmosphere")

local cframesByDescendant = {}
local sizesByDescendant = {}
local tweens = {}

local heartbeatConnection = nil

local v3 = {
	Offset = Atmosphere.Offset,
	Density = Atmosphere.Density,
	Color = Atmosphere.Color,
	Decay = Atmosphere.Decay,
	Glare = Atmosphere.Glare,
	Haze = Atmosphere.Haze
}

local random = Random.new()

local function ShootLighting()
	map = workspace:WaitForChild("Map")

	local v4 = map:GetExtentsSize() / 6
	local position = map:GetBoundingBox().Position

	local x = position.X
	local z = position.Z

	local vector3 = Vector3.new(x + random:NextNumber(-v4.X, v4.X), 200, z + random:NextNumber(-v4.Z, v4.Z))

	local raycastResult = workspace:Raycast(vector3, -Vector3.new(0, 210, 0))

	if not raycastResult then
		return
	end

	local v5 = raycastResult.Position + Vector3.new(random:NextNumber(-4, 4), 0, random:NextNumber(-4, 4))

	Laser:Lightning({
		Color = v2[math.random(1, #v2)],
		Start = vector3,
		End = v5,
		Lifetime = 0.8,
		Offset = Random.new():NextNumber(4, 8),
		minWidth = 0.1,
		maxWidth = 2,
		Bursts = 1
	})

	EmitterManager.Emit("EnemyPurpleImpact", CFrame.new(v5), 6)
end

local function disableEffects()
	map = workspace:WaitForChild("Map")
	Atmosphere = Lighting:WaitForChild("Atmosphere")

	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end

	for _, v4 in tweens do
		v4:Cancel()
	end

	for k, v4 in v3 do
		Atmosphere[k] = v4
	end

	for _, light in map.Environment:GetDescendants() do
		if light:IsA("SurfaceLight") then
			TweenService:Create(light, TweenInfo.new(4), { Color = Color3.fromRGB(179, 119, 91) }):Play()
		end
	end

	TweenService:Create(
		map:WaitForChild("InnerParticleDome"),
		TweenInfo.new(10, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ Transparency = 1 }
	):Play()

	for _, descendant in map:WaitForChild("Environment"):WaitForChild("Effects"):GetDescendants() do
		if descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") then
			descendant.Enabled = false
		end

		if not descendant:IsA("BasePart") then
			continue
		end

		if not cframesByDescendant[descendant] then
			cframesByDescendant[descendant] = descendant.CFrame
			sizesByDescendant[descendant] = descendant.Size
		end

		descendant.Size = Vector3.new(0, 0, 0)
		descendant.CFrame *= CFrame.Angles(0, math.rad((math.random(-180, 180))), 0)
		descendant.LocalTransparencyModifier = 1
	end
end

local function phase2()
	Shaker:Shake({ 0.3, 15, 0.5, Vector3.new(0.2, 0.1, 0.2), Vector3.new(2, 0.2, 2) }, 2, 15)

	map = workspace:WaitForChild("Map")
	Atmosphere = Lighting:WaitForChild("Atmosphere")

	local tween = TweenService:Create(
		map.InnerParticleDome,
		TweenInfo.new(10, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ Transparency = 0 }
	)

	local tween2 = TweenService:Create(
		Atmosphere,
		TweenInfo.new(10, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		v
	)

	tween:Play()
	tween2:Play()

	table.insert(tweens, tween)
	table.insert(tweens, tween2)

	local total = 0
	local v4 = Random.new():NextNumber(0.5, 1.5)

	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt

		if v4 < total then
			total = 0
			v4 = Random.new():NextNumber(0.5, 1.5)
			ShootLighting()
		end

		map.InnerParticleDome.CFrame *= CFrame.Angles(0, math.rad(90 * dt), 0)
	end)

	for _, light in map.Environment:GetDescendants() do
		if light:IsA("SurfaceLight") then
			TweenService:Create(light, TweenInfo.new(4), { Color = Color3.fromRGB(77, 38, 134) }):Play()
		end
	end

	for _, descendant in map.Environment.Effects:GetDescendants() do
		if descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") then
			descendant.Enabled = true
		end

		if not descendant:IsA("BasePart") then
			continue
		end

		local tween3 = TweenService:Create(
			descendant,
			TweenInfo.new(10, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			{
				LocalTransparencyModifier = 0,
				CFrame = cframesByDescendant[descendant],
				Size = sizesByDescendant[descendant]
			}
		)

		tween3:Play()
		table.insert(tweens, tween3)

		TimescaleUtilities.Wait(0.045)
	end
end

TagReplicator.hook("HalloweenMap", function(_, object)
	if not object:Get("Phase2Active") then
		disableEffects()
	end

	object:GetStateChangedSignal("Phase2Active"):Connect(function(p)
		if p then
			phase2()
		else
			disableEffects()
		end
	end)
end)

return function() end