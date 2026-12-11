local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local TreeReplace = { map = nil, data = {}, _treesSpawn = {}, _threads = {} }

local random = Random.new()

local function rng(p) -- 5 equivalent calls inferred from this helper
	return random:NextNumber(-1, 1) * p
end

local function createTree(parent, item)
	local v = TreeReplace._treesSpawn[parent]

	TreeReplace.data[parent].canClone = true

	local clone = TreeReplace.map.Tree:Clone()

	local v2 = v * CFrame.new(0, -20, 0)

	clone:PivotTo(v2)
	clone.Parent = TreeReplace.map.NewTrees

	parent:SetAttribute("Effect", true)

	EmitterManager.Emit("EnergyExplosion", item.obj.CFrame, 1.5, 1.5, false)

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

function TreeReplace:rewind()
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

function TreeReplace:replace()
	local v = {}

	if not self.map:FindFirstChild("NewTrees") then
		local newTrees = Instance.new("Folder")
		newTrees.Name = "NewTrees"
		newTrees.Parent = self.map
	end

	local children = self.map.Trees:GetChildren()

	for i = 1, #children do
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

	Shaker:Shake({ 15, 10, 0, Vector3.new(0, 0.05, 0), Vector3.new(0.1, 0, 0.1) }, 0, 4)

	table.insert(self._threads, task.spawn(function()
		for _, v2 in v do
			moveObjects(v2)
			TimescaleUtilities.Wait(0.1)
		end
	end))
end

return TreeReplace