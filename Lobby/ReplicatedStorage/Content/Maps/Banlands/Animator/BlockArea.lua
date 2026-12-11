local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local v = {}

local function toggleTransparency(folder, localTransparencyModifier: number)
	for _, instance in { folder, unpack(folder:GetDescendants()) } do
		if not (instance:IsA("Beam") or instance:IsA("ParticleEmitter") or instance:IsA("Trail") or instance:IsA("BasePart")) then
			continue
		end

		instance.LocalTransparencyModifier = localTransparencyModifier
	end
end

local function getBlockAreaByIndex(p, p2: number)
	local environment = p.Environment
	local child = environment.Blocks:FindFirstChild(`BlockArea{p2}`)

	assert(child, `BlockArea not found for index: {p2}`)

	local children = {}

	for _, child2 in environment.PathCrystals:GetChildren() do
		if string.match(child2.Name, `CrystalUnderground{p2}`) then
			table.insert(children, child2)
		end
	end

	return child, children
end

local BlockArea = {}

function BlockArea.activate(p, p2: number)
	local blockAreaByIndex, v2 = getBlockAreaByIndex(p, p2)

	if v[blockAreaByIndex] then
		return
	end

	local v3 = Maid.new()

	local function addConnection(object, p3)
		local connection = object:Connect(p3)

		v3:Mark(function()
			if connection.Connected then
				connection:Disconnect()
			end
		end)

		return connection
	end

	local function addTween(instance, tweenInfo, goal) -- 1 equivalent call inferred from this helper
		local tween = TweenService:Create(instance, tweenInfo, goal)

		tween:Play()
		v3:Mark(function()
			tween:Cancel()
		end)

		return tween
	end

	local function addSpring(data, fn)
		local v4 = SpringClass.new(data.start, data.damper, data.speed)

		if data.velocity then
			v4.v = data.velocity
		end

		if data.target then
			v4.t = data.target
		end

		if data.start then
			v4.p = data.start
		end

		local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
			fn(v4, dt)
		end)
		v3:Mark(function()
			if renderSteppedConnection.Connected then
				renderSteppedConnection:Disconnect()
			end
		end)

		return function()
			if renderSteppedConnection.Connected then
				renderSteppedConnection:Disconnect()
			end
		end
	end

	for _, v4 in v2 do
		local pivot = v4.Left:GetPivot()
		local pivot2 = v4.Right:GetPivot()

		local v5 = {
			start = 120,
			target = 0,
			speed = 10,
			damper = 0.7,
			velocity = 200
		}

		addSpring(v5, function(p3, _: number)
			v4.Left:PivotTo(pivot * CFrame.Angles(math.rad(p3.p), 0, 0))
		end)

		addSpring(v5, function(p3, _: number)
			v4.Right:PivotTo(pivot2 * CFrame.Angles(-math.rad(p3.p), 0, 0))
		end)

		v3:Mark(function()
			v4.Left:PivotTo(pivot)
			v4.Right:PivotTo(pivot2)
		end)

		toggleTransparency(v4, 0)
	end

	local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

	for _, instance in { blockAreaByIndex, unpack(blockAreaByIndex:GetDescendants()) } do
		if not (instance:IsA("Beam") or instance:IsA("ParticleEmitter") or instance:IsA("Trail") or instance:IsA("BasePart")) then
			continue
		end

		instance.LocalTransparencyModifier = 1

		local thread = task.delay(0.3, function()
			addTween(instance, tweenInfo, { LocalTransparencyModifier = 0 }) -- inferred equivalent call
		end)

		v3:Mark(function()
			if thread then
				task.cancel(thread)
				thread = nil
			end

			instance.LocalTransparencyModifier = 0
		end)
	end

	v[blockAreaByIndex] = v3

	task.delay(1.3, function()
		v3:Sweep()
		v[blockAreaByIndex] = nil
	end)
end

function BlockArea.deactivate(p, p2: number)
	local blockAreaByIndex, v2 = getBlockAreaByIndex(p, p2)
	local v3 = v[blockAreaByIndex]

	if v3 then
		v3:Sweep()
		v[blockAreaByIndex] = nil
	end

	toggleTransparency(blockAreaByIndex, 1)

	for _, v4 in v2 do
		toggleTransparency(v4, 1)
	end
end

return BlockArea