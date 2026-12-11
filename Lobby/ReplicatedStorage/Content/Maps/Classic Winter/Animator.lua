local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local v = nil
local channel = Network.Channel("Map")

local v2 = 0
local position = nil
local v3 = {}
local set = {}

local overlapParams = OverlapParams.new()

local v4 = { Color3.fromRGB(20, 16, 6), Color3.fromRGB(11, 28, 35), Color3.fromRGB(6, 0, 0) }

local ClockTime = game.Lighting.ClockTime

local function createExplosion(position2: Vector3)
	local explosion = Instance.new("Explosion")
	explosion.TimeScale = GameState.TimeScale
	explosion.Position = position2

	explosion.BlastPressure = 0
	explosion.BlastRadius = 0
	explosion.DestroyJointRadiusPercent = 0
	explosion.ExplosionType = Enum.ExplosionType.NoCraters

	local parent = Create("Part", {
		CanCollide = false,
		Anchored = true,
		Transparency = 1,
		Position = position2,
		Size = Vector3.new(1, 1, 1),
		Parent = workspace
	})

	local create = Create("Sound", {
		SoundId = "rbxassetid://12221984",
		Parent = parent,
		Volume = 0.1
	})

	create:Play()

	create.Ended:Connect(function()
		parent:Destroy()
		create:Destroy()
	end)

	explosion.Parent = workspace
end

local function corrupt()
	local partBoundsInRadius = workspace:GetPartBoundsInRadius(position, v2, overlapParams)

	for _, instance in partBoundsInRadius do
		if v3[instance] then
			continue
		end

		v3[instance] = { Color = instance.Color }

		TweenService:Create(instance, TweenInfo.new(5), {
			Color = v4[math.random(1, #v4)]
		}):Play()
	end
end

local function flingTrees()
	local partBoundsInRadius = workspace:GetPartBoundsInRadius(position, v2, overlapParams)

	for _, v5 in partBoundsInRadius do
		if not v5:IsDescendantOf(v.Environment:FindFirstChild("Trees", true)) or set[v5] then
			continue
		end

		TimescaleUtilities.Wait(0.02)

		createExplosion(v5.Position)

		set[v5] = true

		local clone = v5:Clone()
		clone.Parent = workspace

		clone.AssemblyLinearVelocity = Vector3.new(math.random(-10, 10), math.random(10, 20) * 2, math.random(-10, 10))
		clone.AssemblyAngularVelocity = Vector3.new(math.random(-10, 10), math.random(-10, 10), math.random(-10, 10))

		TweenService:Create(clone, TweenInfo.new(5), {
			Size = clone.Size * 0.4,
			Transparency = 1
		}):Play()

		clone.Anchored = false
		clone.CustomPhysicalProperties = PhysicalProperties.new(Enum.Material.Glass)

		Create("BodyForce", { Parent = clone, Force = Vector3.new(0, 50, 0) })

		v5.CanCollide = false
		v5.CanQuery = false
		v5.Transparency = 1

		TimescaleUtilities.Delay(5, function()
			clone:Destroy()
		end)
	end
end

local v5 = {
	{
		wave = 2,
		run = function()
			v2 = 10
			corrupt()
		end
	},
	{
		wave = 3,
		run = function()
			v2 = 15
			corrupt()
		end
	},
	{
		wave = 4,
		run = function()
			v2 = 20
			corrupt()
		end
	},
	{
		wave = 5,
		run = function()
			v2 = 35
			corrupt()

			TweenService:Create(game.Lighting, TweenInfo.new(10, Enum.EasingStyle.Linear), {
				ClockTime = 6.3
			}):Play()
		end
	},
	{
		wave = 6,
		run = function()
			v2 = 45
			corrupt()
		end
	},
	{
		wave = 7,
		run = function()
			v2 = 58
			corrupt()
		end
	},
	{
		wave = 8,
		run = function()
			v2 = 65
			corrupt()
		end
	},
	{
		wave = 9,
		run = function()
			v2 = 78
			corrupt()
		end
	},
	{
		wave = 10,
		run = function()
			v2 = 83
			corrupt()
		end
	},
	{
		wave = 11,
		run = function()
			v2 = 95
			corrupt()
			flingTrees()
		end
	},
	{
		wave = 12,
		run = function()
			v2 = 120
			corrupt()
			flingTrees()
		end
	}
}

local function onWaveChange(i, p) -- 1 equivalent call inferred from this helper
	for _, v6 in v5 do
		if i ~= v6.wave then
			continue
		end

		task.spawn(v6.run)

		if not p then
			break
		end
	end
end

local function cancelEvents()
	for k, v6 in pairs(v3) do
		k.Color = v6.Color
	end

	for instance, _ in pairs(set) do
		local position2 = instance.Position
		local size = instance.Size

		instance.Position -= Vector3.new(0, 50, 0)
		instance.Size = size * 0.5

		TweenService:Create(instance, TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
			Position = position2,
			Transparency = 0,
			Size = size
		}):Play()
	end

	TweenService:Create(game.Lighting, TweenInfo.new(2, Enum.EasingStyle.Linear), {
		ClockTime = ClockTime
	}):Play()

	v3 = {}
	set = {}
end

return function(p, object)
	v = p

	position = v.Environment.Portal:GetPivot().Position

	overlapParams.FilterDescendantsInstances = { v.Environment, workspace:WaitForChild("Cliff") }
	overlapParams.FilterType = Enum.RaycastFilterType.Include
	object:Mark(channel:On("TransitionScene", onWaveChange))

	local wave = GameState.Wave

	if wave and wave > 0 then
		for i = 1, wave do
			onWaveChange(i, true) -- inferred equivalent call
		end
	end
end