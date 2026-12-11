local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local SpreadCorruption = {
	map = nil,
	maid = nil,
	data = {},
	_radius = 0,
	_startPosition = Vector3.new(0, 0, 0),
	started = false,
	_breakAway = {},
	_corruptionParts = {},
	_models = {},
	_connections = {}
}

local connections = {}
local renderSteppedConnection = nil
local renderSteppedConnection2 = nil
local overlapParams = OverlapParams.new()

local v = { Color3.fromRGB(17, 17, 9), Color3.fromRGB(25, 11, 12), Color3.fromRGB(0, 0, 0) }

local function rng(p) -- 10 equivalent calls inferred from this helper
	return Random.new():NextNumber(-1, 1) * p
end

local function tween(p, p2, p3, p4, p5, p6)
	local total = 0
	local v2 = p2[p3]

	if connections[p2] then
		connections[p2]:Disconnect()
	end

	connections[p2] = RunService.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale / p

		local value = TweenService:GetValue(total, p5, p6)

		p2[p3] = v2:Lerp(p4, value)

		if value >= 1 then
			connections[p2]:Disconnect()
		end
	end)
end

function SpreadCorruption:rewind()
	for _, connection in self._connections do
		connection:Disconnect()
	end

	if renderSteppedConnection2 then
		renderSteppedConnection2:Disconnect()
		renderSteppedConnection2 = nil
	end

	local cframesByObj = {}
	local total = 0

	for _, v2 in self._breakAway do
		cframesByObj[v2.obj] = v2.obj.CFrame
	end

	for _, corruptionPart in self._corruptionParts do
		local obj = corruptionPart.obj
		local color = corruptionPart.color
		local linear = Enum.EasingStyle.Linear
		local inOut = Enum.EasingDirection.InOut
		local total2 = 0
		local color2 = obj.Color

		if connections[obj] then
			connections[obj]:Disconnect()
		end

		local v2 = 1
		local v3 = "Color"
		connections[obj] = RunService.RenderStepped:Connect(function(dt)
			total2 += dt * GameState.TimeScale / v2

			local value = TweenService:GetValue(total2, linear, inOut)

			obj[v3] = color2:Lerp(color, value)

			if value >= 1 then
				connections[obj]:Disconnect()
			end
		end)
	end

	local breakAway = self._breakAway

	for _, model in self._models do
		model.model:PivotTo(model.oringnalPivot)

		if model.model.PrimaryPart then
			model.model.PrimaryPart.Anchored = false
		end
	end

	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		local v2 = {}
		local objs = {}

		total += dt * GameState.TimeScale

		if total > 1 then
			renderSteppedConnection:Disconnect()
			return
		end

		for _, v3 in breakAway do
			local value = TweenService:GetValue(total, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			table.insert(v2, (cframesByObj[v3.obj]:Lerp(v3.oringnalCFrame, value)))
			table.insert(objs, v3.obj)
		end

		workspace:BulkMoveTo(objs, v2)
	end)

	self.data = {}
	self._breakAway = {}
	self._corruptionParts = {}
	self._models = {}

	TimescaleUtilities.Delay(3, function()
		for _, connection in connections do
			connection:Disconnect()
		end

		connections = {}
	end)
end

function SpreadCorruption:spinModel(instance)
	local pivot = instance:GetPivot()

	local total = 0

	if instance.PrimaryPart then
		instance.PrimaryPart.Anchored = true
	end

	table.insert(self._models, { model = instance, oringnalPivot = pivot })

	local v2 = pivot * CFrame.new(rng(5), pivot.Position.Y + math.random(20, 30), rng(5)) * CFrame.Angles(rng(40), rng(40), rng(40)) -- inferred equivalent call

	table.insert(self._connections, RunService.RenderStepped:Connect(function(dt)
		local v3 = dt * GameState.TimeScale
		total += v3

		instance:PivotTo(pivot:Lerp(
			v2,
			(TweenService:GetValue(total / 60, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
		) * CFrame.Angles(0, math.rad(total * 45), 0))
	end))
end

function SpreadCorruption:corruptModel(folder)
	local descendants = folder:GetDescendants()

	for _, part in descendants do
		if not part:IsA("BasePart") or table.find(self.data, part) then
			continue
		end

		table.insert(self.data, part)

		local v2 = v[math.random(1, #v)]

		table.insert(self._corruptionParts, { obj = part, color = part.Color })

		local linear = Enum.EasingStyle.Linear
		local inOut = Enum.EasingDirection.InOut
		local total = 0
		local color = part.Color

		if connections[part] then
			connections[part]:Disconnect()
		end

		local v3 = 7
		local v4 = "Color"
		connections[part] = RunService.RenderStepped:Connect(function(dt)
			total += dt * GameState.TimeScale / v3

			local value = TweenService:GetValue(total, linear, inOut)

			part[v4] = color:Lerp(v2, value)

			if value >= 1 then
				connections[part]:Disconnect()
			end
		end)
	end
end

function SpreadCorruption:corruptEverything()
	local children = self.map:GetChildren()

	if workspace:FindFirstChild("Ground") then
		for _, part in workspace.Ground:GetChildren() do
			if not part:IsA("BasePart") or table.find(self.data, part) then
				continue
			end

			table.insert(self.data, part)

			local v2 = v[math.random(1, #v)]

			table.insert(self._corruptionParts, { obj = part, color = part.Color })

			local linear = Enum.EasingStyle.Linear
			local inOut = Enum.EasingDirection.InOut
			local total = 0
			local color = part.Color

			if connections[part] then
				connections[part]:Disconnect()
			end

			local v3 = 7
			local v4 = "Color"
			connections[part] = RunService.RenderStepped:Connect(function(dt)
				total += dt * GameState.TimeScale / v3

				local value = TweenService:GetValue(total, linear, inOut)

				part[v4] = color:Lerp(v2, value)

				if value >= 1 then
					connections[part]:Disconnect()
				end
			end)
		end
	end

	for _, folder in children do
		if not folder:IsA("Folder") or string.find(string.lower(folder.Name), "ghost_tree") then
			continue
		end

		for _, part in folder:GetDescendants() do
			if not part:IsA("BasePart") or table.find(self.data, part) or part.Parent.Name == "Portal" then
				continue
			end

			table.insert(self.data, part)

			local v2 = v[math.random(1, #v)]

			table.insert(self._corruptionParts, { obj = part, color = part.Color })

			local exponential = Enum.EasingStyle.Exponential
			local out = Enum.EasingDirection.Out
			local total = 0
			local color = part.Color

			if connections[part] then
				connections[part]:Disconnect()
			end

			local v3 = 6
			local v4 = "Color"
			local v5 = part
			connections[part] = RunService.RenderStepped:Connect(function(dt)
				total += dt * GameState.TimeScale / v3

				local value = TweenService:GetValue(total, exponential, out)

				v5[v4] = color:Lerp(v2, value)

				if value >= 1 then
					connections[v5]:Disconnect()
				end
			end)
		end
	end
end

function SpreadCorruption:start(radius: number)
	self._radius = radius

	if self.started then
		return
	end

	self.started = true

	local total = 0

	renderSteppedConnection2 = RunService.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale

		local v2 = {}
		local objs = {}

		for _, v3 in self._breakAway do
			v3.elasped += dt * GameState.TimeScale / 50

			local value = TweenService:GetValue(v3.elasped, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

			local v4 = 1 - v3.elasped

			if not v3.inverse then
				v4 = v3.elasped
			end

			table.insert(
				v2,
				v3.oringnalCFrame:Lerp(v3.randomCFrame, value) * CFrame.new(
					0,
					math.sin(tick() - v3.startTime) * GameState.TimeScale,
					0
				) * CFrame.Angles(0, math.rad(v4 * v3.randomSpeed), 0)
			)
			table.insert(objs, v3.obj)
		end

		workspace:BulkMoveTo(objs, v2)

		if total > 1 then
			local partBoundsInRadius = workspace:GetPartBoundsInRadius(self._startPosition, self._radius, overlapParams)

			for _, obj in partBoundsInRadius do
				if table.find(self.data, obj) then
					continue
				end

				table.insert(self.data, obj)

				local v3 = { obj = obj, color = obj.Color }

				table.insert(self._corruptionParts, v3)

				local v4 = v[math.random(1, #v)]

				if string.find(string.lower(obj.Name), "water") then
					v4 = Color3.fromRGB(103, 95, 34)
				end

				local linear = Enum.EasingStyle.Linear
				local inOut = Enum.EasingDirection.InOut
				local total2 = 0
				local color = obj.Color

				if connections[obj] then
					connections[obj]:Disconnect()
				end

				local v5 = 4
				local v6 = "Color"
				connections[obj] = RunService.RenderStepped:Connect(function(dt2)
					total2 += dt2 * GameState.TimeScale / v5

					local value = TweenService:GetValue(total2, linear, inOut)

					obj[v6] = color:Lerp(v4, value)

					if value >= 1 then
						connections[obj]:Disconnect()
					end
				end)

				if not obj:IsDescendantOf(self.map.BreakAway) then
					continue
				end

				local randomCFrame = obj.CFrame * CFrame.new(rng(5), obj.Position.Y + math.random(20, 30), rng(5)) * CFrame.Angles(rng(40), rng(40), rng(40)) -- inferred equivalent call
				table.insert(self._breakAway, {
					obj = obj,
					randomCFrame = randomCFrame,
					oringnalCFrame = obj.CFrame,
					elasped = 0,
					inverse = math.random(1, 2) == 1,
					randomSpeed = math.random(300, 700),
					startTime = tick(),
					color = obj.Color,
					transparency = obj.Transparency
				})

				obj.CanTouch = false
				obj.CanCollide = false
				obj.CanQuery = false
			end

			total = 0
		end
	end)
end

function SpreadCorruption:init()
	self._startPosition = self.map:WaitForChild("Environment"):WaitForChild("Portal"):GetPivot().Position
	overlapParams.FilterType = Enum.RaycastFilterType.Include
	overlapParams.FilterDescendantsInstances = {
		self.map:WaitForChild("BreakAway"),
		self.map:WaitForChild("Environment"),
		self.map:WaitForChild("Water"),
		workspace:WaitForChild("Cliff")
	}

	for _, part in self.map.BreakAway:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanQuery = true
		end
	end
end

return SpreadCorruption