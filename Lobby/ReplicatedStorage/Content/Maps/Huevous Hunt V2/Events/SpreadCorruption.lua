local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local SpreadCorruption = {
	map = nil,
	maid = nil,
	data = {},
	corruptedModels = {},
	_radius = 0,
	_startPosition = Vector3.new(0, 0, 0),
	started = false,
	_breakAway = {},
	_corruptionParts = {},
	_connections = {}
}

local connections = {}
local connection = nil

local v = { Color3.fromRGB(2, 16, 39), Color3.fromRGB(31, 31, 31), Color3.fromRGB(82, 82, 82) }

local function rng(p) -- 5 equivalent calls inferred from this helper
	return Random.new():NextNumber(-1, 1) * p
end

local function tween(p, p2, p3, p4, p5, p6)
	local total = 0
	local v2 = p2[p3]

	if connections[p2] then
		connections[p2]:Disconnect()
	end

	connections[p2] = RunService.Heartbeat:Connect(function(dt)
		total += dt * GameState.TimeScale / p

		local value = TweenService:GetValue(total, p5, p6)

		p2[p3] = v2:Lerp(p4, value)

		if value >= 1 then
			connections[p2]:Disconnect()
		end
	end)
end

function SpreadCorruption:rewind()
	for _, connection2 in self._connections do
		connection2:Disconnect()
	end

	if connection then
		connection:Disconnect()
		connection = nil
	end

	local v2 = {}

	for _, v3 in self._breakAway do
		v2[v3.obj] = v3.obj.CFrame
	end

	for _, corruptionPart in self._corruptionParts do
		local obj = corruptionPart.obj
		local color = corruptionPart.color
		local linear = Enum.EasingStyle.Linear
		local inOut = Enum.EasingDirection.InOut
		local total = 0
		local color2 = obj.Color

		if connections[obj] then
			connections[obj]:Disconnect()
		end

		local v3 = 1
		local v4 = "Color"
		connections[obj] = RunService.Heartbeat:Connect(function(dt)
			total += dt * GameState.TimeScale / v3

			local value = TweenService:GetValue(total, linear, inOut)

			obj[v4] = color2:Lerp(color, value)

			if value >= 1 then
				connections[obj]:Disconnect()
			end
		end)
	end

	for k, cframe in self.corruptedModels do
		k:PivotTo(cframe)

		if k.PrimaryPart then
			k.PrimaryPart.Anchored = false
		end
	end

	self.data = {}
	self._breakAway = {}
	self._corruptionParts = {}
	self.corruptedModels = {}

	TimescaleUtilities.Delay(3, function()
		for _, connection2 in connections do
			connection2:Disconnect()
		end

		connections = {}
	end)
end

function SpreadCorruption:spinModel(instance)
	if self.corruptedModels[instance] then
		return
	end

	local pivot = instance:GetPivot()
	local total = 0

	if instance.PrimaryPart then
		instance.PrimaryPart.Anchored = true
	end

	self.corruptedModels[instance] = pivot

	local v2 = pivot * CFrame.new(rng(5), pivot.Position.Y + math.random(20, 30), rng(5)) * CFrame.Angles(rng(40), rng(40), rng(40)) -- inferred equivalent call

	table.insert(self._connections, RunService.Heartbeat:Connect(function(dt)
		local v3 = dt * GameState.TimeScale
		total += v3

		instance:PivotTo(pivot:Lerp(
			v2,
			(TweenService:GetValue(total / 60, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
		) * CFrame.Angles(0, math.rad(total * 45), 0))
	end))
end

function SpreadCorruption:corruptModel(folder)
	if self.corruptedModels[folder] then
		return
	end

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
		connections[part] = RunService.Heartbeat:Connect(function(dt)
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
			connections[part] = RunService.Heartbeat:Connect(function(dt)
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
			if not part:IsA("BasePart") or table.find(self.data, part) then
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
			connections[part] = RunService.Heartbeat:Connect(function(dt)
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

return SpreadCorruption