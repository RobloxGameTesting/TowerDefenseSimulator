local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local SpreadCorruption = require(script.Parent.Events:WaitForChild("SpreadCorruption"))
local TreeReplace = require(script.Parent.Events:WaitForChild("TreeReplace"))

local channel = NewNetwork.Channel("Map")

local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Include
local v = false
local random = Random.new(5)

local v2 = nil
local v3 = nil
local v4 = {}
local v5 = {}

local function bezier(position, p, position2, p2) -- 1 equivalent call inferred from this helper
	return (1 - p2) ^ 2 * position + 2 * (1 - p2) * p2 * p + p2 ^ 2 * position2
end

local function ShootLighting()
	local v6 = { Color3.fromRGB(0, 170, 255), Color3.fromRGB(160, 76, 255) }

	local halfSize = v3.Ray.Size / 2
	local position = v3.Ray.Position

	local x = position.X
	local z = position.Z

	local vector3 = Vector3.new(
		x + random:NextNumber(-halfSize.X, halfSize.X),
		position.Y,
		z + random:NextNumber(-halfSize.Z, halfSize.Z)
	)

	local raycastResult = workspace:Raycast(vector3, -Vector3.new(0, 210, 0))

	if not raycastResult then
		return
	end

	local v7 = raycastResult.Position + Vector3.new(random:NextNumber(-4, 4), 0, random:NextNumber(-4, 4))

	Laser:Lightning({
		Color = v6[math.random(1, #v6)],
		Start = Vector3.new(vector3.X, 300, vector3.Z),
		End = v7,
		Lifetime = 0.8,
		Offset = Random.new():NextNumber(4, 8),
		minWidth = 0.1,
		maxWidth = 2,
		Bursts = 1
	})

	EmitterManager.Emit("EnergyExplosion", CFrame.new(v7), 6)
end

local function reset()
	v = false

	SpreadCorruption:rewind()

	for _, v6 in v5 do
		task.cancel(v6)
	end

	for instance, transparency in v4 do
		if typeof(transparency) == "number" then
			TweenService:Create(instance, TweenInfo.new(2), { Transparency = transparency }):Play()
		elseif typeof(transparency) == "function" then
			transparency()
		end
	end

	v4 = {}
	v5 = {}
end

local function storm()
	if not v5.Lightning then
		v5.Lightning = task.spawn(function()
			while true do
				ShootLighting()
				task.wait(Random.new():NextNumber(0.5, 1.5))
			end
		end)
	end
end

local function dome()
	if not v4.Dome then
		local tween = TweenService:Create(v3.InnerParticleDome, TweenInfo.new(10), {
			Transparency = 0
		})

		tween:Play()

		TweenService:Create(Lighting, TweenInfo.new(10), { ClockTime = 0 }):Play()

		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			v3.InnerParticleDome.CFrame *= CFrame.Angles(0, math.rad(dt * 90 * GameState.TimeScale), 0)
		end)

		function v4.Dome()
			heartbeatConnection:Disconnect()

			TweenService:Create(Lighting, TweenInfo.new(1), { ClockTime = 14 }):Play()

			tween:Cancel()
			TweenService:Create(v3.InnerParticleDome, TweenInfo.new(1), { Transparency = 1 }):Play()
		end
	end
end

local function onWaveChange(p, p2)
	local v6 = 10 + p ^ 1.675

	if p2 >= 30 and not v5.Lightning then
		v5.Lightning = task.spawn(function()
			while true do
				ShootLighting()
				task.wait(Random.new():NextNumber(0.5, 1.5))
			end
		end)
	end

	if p % 1 == 0 then
		local v7 = nil

		while not v7 and #SpreadCorruption.corruptedModels < v2 do
			v7 = v3.Trees:GetChildren()[math.random(1, #v3.Trees:GetChildren())]
		end

		if v7 then
			SpreadCorruption:corruptModel(v7)
			SpreadCorruption:spinModel(v7)
		end
	end

	if p2 >= 28 then
		dome()
	end

	if p2 >= 20 and not v then
		v = true

		for _, child in v3.CarBroken:GetChildren() do
			local child2 = v3.Car:FindFirstChild(child.Name)

			if not v4[child] then
				local cframe = child.CFrame
				v4[child] = function()
					child.CFrame = cframe
					child.Transparency = 0
					child.CanCollide = true
					child2.Transparency = 1
				end
			end

			if not child2 then
				continue
			end

			local position = child.Position

			local v7 = position + Vector3.new(math.random(-10, 10), math.random(4, 9), math.random(-10, 10))
			local position2 = child2.Position

			local total = 0
			local heartbeatConnection = nil
			local orientation = child.Orientation
			local v8 = child2.Orientation + Vector3.new(0, 360, 0)
			local v9 = orientation
			local number = Random.new():NextNumber(0.8, 2.1)

			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				total += dt * number
				local v10 = math.clamp(total, 0, 1)

				if v10 == 1 then
					heartbeatConnection:Disconnect()
					child.Transparency = 1
					child.CanCollide = false
					child2.Transparency = 0
				end

				child.Position = bezier(position, v7, position2, v10) -- inferred equivalent call
				orientation = v9:Lerp(v8, v10)
				child.Orientation = orientation
			end)
		end
	end

	local partBoundsInRadius = workspace:GetPartBoundsInRadius(v3.StartingPoint.Position, v6, overlapParams)

	for _, instance in partBoundsInRadius do
		local transparency = instance.Transparency
		local transparency2 = instance.Parent.Name == "Corrupted" and 0 or 1

		if not v4[instance] then
			v4[instance] = transparency
		end

		TweenService:Create(instance, TweenInfo.new(2), { Transparency = transparency2 }):Play()
	end
end

local function win()
	for i, part in workspace.Ground.Ground:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		if i % 4 == 0 then
			task.wait()
		end

		TweenService:Create(part, TweenInfo.new(6), {
			Color = Color3.fromRGB(7, math.random(90, 100), 40)
		}):Play()
	end

	for _, part in v3.Flowers:GetDescendants() do
		if part:IsA("BasePart") then
			TweenService:Create(part, TweenInfo.new(2), { Transparency = 0 }):Play()
		end
	end

	Lighting.MoreSuttleSky:Destroy()
	Create("SunRaysEffect", { Parent = Lighting })

	reset()
	TreeReplace:replace()

	TweenService:Create(v3.Neon, TweenInfo.new(3), { Color = Color3.fromRGB(59, 255, 134) }):Play()
end

return function(map, object)
	v3 = map
	overlapParams.FilterDescendantsInstances = { map:WaitForChild("Road") }
	v2 = #map.Trees:GetChildren()

	object:Mark(channel:onEvent("Lose", function()
		for _, child in map.Trees:GetChildren() do
			dome()

			if not v5.Lightning then
				v5.Lightning = task.spawn(function()
					while true do
						ShootLighting()
						task.wait(Random.new():NextNumber(0.5, 1.5))
					end
				end)
			end

			SpreadCorruption:corruptModel(child)
			SpreadCorruption:spinModel(child)
		end

		SpreadCorruption:corruptEverything()
	end))

	TreeReplace.map = map
	SpreadCorruption.map = map

	object:Mark(channel:onEvent("Win", win))
	object:Mark(channel:onEvent("TransitionScene", onWaveChange))
	object:Mark(channel:onEvent("Reset", reset))
end