local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local TreeCorruption = {
	map = nil,
	maid = nil,
	data = {},
	_treesSpawn = {},
	_threads = {}
}

local random = Random.new()

local renderSteppedConnection = nil

local function rng(p) -- 5 equivalent calls inferred from this helper
	return random:NextNumber(-1, 1) * p
end

local function lerp(p, p2, value) -- 3 equivalent calls inferred from this helper
	return p + (p2 - p) * value
end

local function tween(p, p2, p3, p4, p5, p6)
	local total = 0
	local v = p2[p3]

	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
	end

	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale / p

		local value = TweenService:GetValue(total, p5, p6)

		p2[p3] = lerp(v, p4, value) -- inferred equivalent call

		if value >= 1 then
			renderSteppedConnection:Disconnect()
		end
	end)
end

local function createTree(parent, item)
	local v = TreeCorruption._treesSpawn[parent]

	TreeCorruption.data[parent].canClone = true

	local clone = TreeCorruption.map.GhostTrees["Ghost_Tree_" .. math.random(1, 2)]:Clone()

	local v2 = v * CFrame.new(0, -20, 0)

	clone:PivotTo(v2)
	clone.Parent = TreeCorruption.map.NewTrees

	parent:SetAttribute("Effect", true)

	EmitterManager.Emit("EnergyExplosion", item.obj.CFrame, 1.5, 1.5, false)
	local clone2 = TreeCorruption.map.Misc.Explosion1:Clone()
	clone2.Volume = 0.2
	clone2.Parent = clone:GetChildren()[1]
	clone2.PlaybackSpeed = random:NextNumber(0.85, 1.15)
	clone2:Play()

	clone2.Ended:Connect(function()
		parent:Destroy()
	end)

	local heartbeatConnection = nil
	local total = 0
	local v3 = 1 * math.random(2, 4)
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		if not (clone and clone.Parent) then
			heartbeatConnection:Disconnect()
			return
		end

		total += dt * GameState.TimeScale / v3

		local value = TweenService:GetValue(total, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

		clone:PivotTo(v2:Lerp(v, value))

		if value >= 1 then
			heartbeatConnection:Disconnect()
		end
	end)
end

local function moveObjects(items)
	local _ = { dtMultiplier = 6, gravity = -1.2, velocity = 2 }

	for _, item in items do
		local parent = item.obj.Parent

		if parent and parent:IsA("Model") and not parent:GetAttribute("Effect") then
			createTree(parent, item)
		end

		local number = Random.new():NextNumber()
		local size = item.obj.Size
		ItemDrop.Drop(item.obj.Position, item.randomCFrame.Position, item.obj, 6, -1.2, 2, function(p, p2, p3)
			CFrame.new()
			local v = CFrame.lookAt(p2, p3) * CFrame.Angles(number + p, 0, 0)
			item.obj.Size = size:Lerp(Vector3.new(0, 0, 0), p / 6)

			return v - v.Position
		end):andThen(function(_)
			local parent2 = item.obj.Parent

			if parent2 and parent2:IsA("Model") and parent2.Parent then
				parent2:Destroy()
			end
		end)
	end
end

function TreeCorruption:rewind()
	if not self.map:FindFirstChild("NewTrees") then
		return
	end

	for _, thread in self._threads do
		task.cancel(thread)
	end

	self.map.NewTrees:ClearAllChildren()

	for _, v in self.data do
		if not v.canClone then
			continue
		end

		v.tree:PivotTo(v.originalCFrame * CFrame.new(0, -10, 0))
		v.tree.Parent = self.map.Trees
		v.startCFrame = v.tree:GetPivot()

		local heartbeatConnection = nil
		local total = 0

		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			total += dt * GameState.TimeScale / 3

			local value = TweenService:GetValue(total, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

			local lerped = v.startCFrame:Lerp(v.originalCFrame, value)
			v.tree:PivotTo(lerped)

			if value >= 1 then
				heartbeatConnection:Disconnect()
			end
		end)
	end

	TimescaleUtilities.Delay(3, function()
		self._treesSpawn = {}
		self.data = {}
		self._threads = {}
	end)
end

function TreeCorruption:start(p: number)
	local v = {}

	if not self.map:FindFirstChild("NewTrees") then
		local newTrees = Instance.new("Folder")
		newTrees.Name = "NewTrees"
		newTrees.Parent = self.map
	end

	local children = self.map.Trees:GetChildren()

	table.sort(children, function(a, b): boolean
		return (a:GetPivot().Position - self.map.KorbloxGate:GetPivot().Position).Magnitude < (b:GetPivot().Position - self.map.KorbloxGate:GetPivot().Position).Magnitude
	end)

	for i = 1, p do
		local child = children[i]

		if not child then
			continue
		end

		v[i] = {}

		self.data[child] = {
			tree = child:Clone(),
			originalCFrame = child:GetPivot(),
			canClone = false
		}

		local pivot = child:GetPivot()

		self._treesSpawn[child] = pivot

		for _, part in child:GetChildren() do
			if not part:IsA("BasePart") then
				continue
			end

			local randomCFrame = part.CFrame * CFrame.new(rng(24), part.CFrame.Position.Y - 10, rng(24)) * CFrame.Angles( -- inferred equivalent call
				math.rad(rng(40)), -- inferred equivalent call
				math.rad(rng(40)), -- inferred equivalent call
				(math.rad(rng(40))) -- inferred equivalent call
			)

			table.insert(v[i], { obj = part, randomCFrame = randomCFrame })
		end
	end

	local lighting = game.Lighting

	local exponential = Enum.EasingStyle.Exponential
	local out = Enum.EasingDirection.Out
	local total = 0
	local exposureCompensation = lighting.ExposureCompensation

	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
	end

	local v2 = 2
	local v3 = "ExposureCompensation"
	local v4 = -1
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale / v2

		local value = TweenService:GetValue(total, exponential, out)

		lighting[v3] = lerp(exposureCompensation, v4, value) -- inferred equivalent call

		if value >= 1 then
			renderSteppedConnection:Disconnect()
		end
	end)

	TimescaleUtilities.Delay(1, function()
		local lighting2 = game.Lighting

		local exponential2 = Enum.EasingStyle.Exponential
		local out2 = Enum.EasingDirection.Out
		local total2 = 0
		local exposureCompensation2 = lighting2.ExposureCompensation

		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
		end

		local v5 = 8
		local v6 = "ExposureCompensation"
		local v7 = 0
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			total2 += dt * GameState.TimeScale / v5

			local value = TweenService:GetValue(total2, exponential2, out2)

			lighting2[v6] = lerp(exposureCompensation2, v7, value) -- inferred equivalent call

			if value >= 1 then
				renderSteppedConnection:Disconnect()
			end
		end)
	end)

	Shaker:Shake({ 15, 10, 0, Vector3.new(0, 0.05, 0), Vector3.new(0.1, 0, 0.1) }, 0, 4)

	table.insert(self._threads, task.spawn(function()
		for _, v5 in v do
			moveObjects(v5)
			TimescaleUtilities.Wait(0.45)
		end
	end))
end

return TreeCorruption