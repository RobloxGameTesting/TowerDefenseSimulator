local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local ShrineBillboardMount = require(ReplicatedStorage.Client.Controllers.Game.ShrineBillboardMount)

local channel = NewNetwork.Channel("Shrines")
local random = Random.new()
local v = {}
local v2 = {}

local function playActivationSound(id: string?) -- 1 equivalent call inferred from this helper
	if typeof(id) ~= "string" or id == "" then
		return
	end

	EasySound.Play({ id = id, volume = 1, destroyOnEnd = true, timeScaled = false })
end

local function mountShrineBillboard(model) -- 2 equivalent calls inferred from this helper
	if v2[model] then
		return
	end

	v2[model] = ShrineBillboardMount.mount(model)
end

local function cleanupShrineBillboard(model) -- 1 equivalent call inferred from this helper
	local v3 = v2[model]

	if not v3 then
		return
	end

	v2[model] = nil
	v3()
end

local function getShrineById(p: string)
	for _, model in CollectionService:GetTagged("Shrine") do
		if model:IsA("Model") and model:GetAttribute("ShrineId") == p then
			return model
		end
	end

	return nil
end

local function waitForShrine(p: string)
	local v3 = os.clock() + 2
	local v4 = getShrineById(p)

	while not v4 and os.clock() < v3 do
		task.wait()
		v4 = getShrineById(p)
	end

	return v4
end

local function stopAnimation(p) -- 10 equivalent calls inferred from this helper
	local connection = v[p]

	if connection then
		connection:Disconnect()
		v[p] = nil
	end
end

local function animateShrine(p: string, cframe: CFrame, flag: boolean, value: number, value2: number)
	task.spawn(function()
		local v3 = waitForShrine(p)

		if not v3 then
			return
		end

		stopAnimation(v3) -- inferred equivalent call
		value = math.max(value or 1, 0.05)
		value2 = math.max(value2 or 8, 0)

		local v4 = cframe + Vector3.new(0, -value2, 0)
		local v5

		if flag then
			v5 = v4
		else
			v5 = v3:GetPivot()
		end

		if flag then
			v4 = cframe
		end

		local total = 0

		v3:PivotTo(v5)

		v[v3] = RunService.Heartbeat:Connect(function(dt)
			if v3.Parent then
				total += dt * (GameState.TimeScale or 1)
				local v6 = math.clamp(total / value, 0, 1)

				local sine = Enum.EasingStyle.Sine
				local v7

				if flag then
					v7 = Enum.EasingDirection.Out
				else
					v7 = Enum.EasingDirection.In
				end

				local value3 = TweenService:GetValue(v6, sine, v7)

				local v8 = (1 - v6) * 0.18
				local vector3 = Vector3.new(
					random:NextNumber(-v8, v8),
					random:NextNumber(-v8, v8),
					random:NextNumber(-v8, v8)
				)

				local cframe2 = CFrame.Angles(
					random:NextNumber(-0.04, 0.04) * (1 - v6),
					random:NextNumber(-0.04, 0.04) * (1 - v6),
					random:NextNumber(-0.04, 0.04) * (1 - v6)
				)

				v3:PivotTo(v5:Lerp(v4, value3) * CFrame.new(vector3) * cframe2)

				if v6 >= 1 then
					v3:PivotTo(v4)
					stopAnimation(v3) -- inferred equivalent call
				end
			else
				stopAnimation(v3) -- inferred equivalent call
			end
		end)
	end)
end

channel:onEvent("Activated", function(position: Vector3, id: string?)
	playActivationSound(id) -- inferred equivalent call
	Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5, { position = position, radius = 140 })
end)

channel:onEvent("Intro", function(p: string, cframe: CFrame, p2: number, p3: number)
	local v3 = p2
	local v4 = p3
	local flag = true
	task.spawn(function()
		local v5 = waitForShrine(p)

		if not v5 then
			return
		end

		stopAnimation(v5) -- inferred equivalent call
		v3 = math.max(v3 or 1, 0.05)
		v4 = math.max(v4 or 8, 0)

		local v6 = cframe + Vector3.new(0, -v4, 0)
		local v7

		if flag then
			v7 = v6
		else
			v7 = v5:GetPivot()
		end

		if flag then
			v6 = cframe
		end

		local total = 0

		v5:PivotTo(v7)

		v[v5] = RunService.Heartbeat:Connect(function(dt)
			if v5.Parent then
				total += dt * (GameState.TimeScale or 1)
				local v8 = math.clamp(total / v3, 0, 1)

				local sine = Enum.EasingStyle.Sine
				local v9

				if flag then
					v9 = Enum.EasingDirection.Out
				else
					v9 = Enum.EasingDirection.In
				end

				local value = TweenService:GetValue(v8, sine, v9)

				local v10 = (1 - v8) * 0.18
				local vector3 = Vector3.new(
					random:NextNumber(-v10, v10),
					random:NextNumber(-v10, v10),
					random:NextNumber(-v10, v10)
				)

				local cframe2 = CFrame.Angles(
					random:NextNumber(-0.04, 0.04) * (1 - v8),
					random:NextNumber(-0.04, 0.04) * (1 - v8),
					random:NextNumber(-0.04, 0.04) * (1 - v8)
				)

				v5:PivotTo(v7:Lerp(v6, value) * CFrame.new(vector3) * cframe2)

				if v8 >= 1 then
					v5:PivotTo(v6)
					stopAnimation(v5) -- inferred equivalent call
				end
			else
				stopAnimation(v5) -- inferred equivalent call
			end
		end)
	end)
end)

channel:onEvent("Outro", function(p: string, cframe: CFrame, p2: number, p3: number)
	local v3 = p2
	local v4 = p3
	local flag = false
	task.spawn(function()
		local v5 = waitForShrine(p)

		if not v5 then
			return
		end

		stopAnimation(v5) -- inferred equivalent call
		v3 = math.max(v3 or 1, 0.05)
		v4 = math.max(v4 or 8, 0)

		local v6 = cframe + Vector3.new(0, -v4, 0)
		local v7

		if flag then
			v7 = v6
		else
			v7 = v5:GetPivot()
		end

		if flag then
			v6 = cframe
		end

		local total = 0

		v5:PivotTo(v7)

		v[v5] = RunService.Heartbeat:Connect(function(dt)
			if v5.Parent then
				total += dt * (GameState.TimeScale or 1)
				local v8 = math.clamp(total / v3, 0, 1)

				local sine = Enum.EasingStyle.Sine
				local v9

				if flag then
					v9 = Enum.EasingDirection.Out
				else
					v9 = Enum.EasingDirection.In
				end

				local value = TweenService:GetValue(v8, sine, v9)

				local v10 = (1 - v8) * 0.18
				local vector3 = Vector3.new(
					random:NextNumber(-v10, v10),
					random:NextNumber(-v10, v10),
					random:NextNumber(-v10, v10)
				)

				local cframe2 = CFrame.Angles(
					random:NextNumber(-0.04, 0.04) * (1 - v8),
					random:NextNumber(-0.04, 0.04) * (1 - v8),
					random:NextNumber(-0.04, 0.04) * (1 - v8)
				)

				v5:PivotTo(v7:Lerp(v6, value) * CFrame.new(vector3) * cframe2)

				if v8 >= 1 then
					v5:PivotTo(v6)
					stopAnimation(v5) -- inferred equivalent call
				end
			else
				stopAnimation(v5) -- inferred equivalent call
			end
		end)
	end)
end)

for _, model in CollectionService:GetTagged("Shrine") do
	if model:IsA("Model") then
		mountShrineBillboard(model) -- inferred equivalent call
	end
end

CollectionService:GetInstanceAddedSignal("Shrine"):Connect(function(model)
	if model:IsA("Model") then
		mountShrineBillboard(model) -- inferred equivalent call
	end
end)

CollectionService:GetInstanceRemovedSignal("Shrine"):Connect(function(model)
	if model:IsA("Model") then
		stopAnimation(model) -- inferred equivalent call
		cleanupShrineBillboard(model) -- inferred equivalent call
	end
end)

return nil