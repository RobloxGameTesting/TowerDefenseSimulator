local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ProjectilePath = require(ReplicatedStorage.Shared.Modules.ProjectilePath)
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)

local v = {}
local activeCount = 0
local preSimulationConnection = nil

local v2 = table.create(256)
local v3 = table.create(256)
local v4 = table.create(64)

local function stepProjectiles(p: number)
	debug.profilebegin("CustomProjectileStep")

	local timeScale = GameState.TimeScale

	if timeScale <= 0 then
		debug.profileend()
		return
	end

	local v5 = p * timeScale

	local fields = TimeField.hasFields()

	debug.profilebegin("CustomProjectileStepLoop")
	local count = 0
	local count2 = 0

	for k, v6 in v do
		local v7

		if fields then
			v7 = v5 * TimeField.scaleAt(v6.lastCFrame.Position)
		else
			v7 = v5
		end

		local elapsedTime = v6.elapsedTime + v7
		local v8 = elapsedTime / v6.timeToDest
		local alpha = v8 > 1 and 1 or v8
		v6.elapsedTime = elapsedTime
		v6.alpha = alpha

		local lastCFrame = v6.onStep(v6)

		if lastCFrame and lastCFrame ~= v6.lastCFrame then
			count2 += 1
			v2[count2] = lastCFrame
			v3[count2] = k
			v6.lastCFrame = lastCFrame
		end

		if not (alpha >= 1) then
			continue
		end

		count += 1
		v4[count] = v6
	end

	debug.profileend()

	if count2 > 0 then
		debug.profilebegin("CustomProjectileBulkMoveTo")
		workspace:BulkMoveTo(v3, v2, Enum.BulkMoveMode.FireCFrameChanged)
		debug.profileend()
	end

	debug.profilebegin("CustomProjectileClearBuffers")

	for i = count2 + 1, #v3 do
		v3[i] = nil
		v2[i] = nil
	end

	debug.profileend()

	debug.profilebegin("CustomProjectileFinish")

	for i = 1, count do
		local v6 = v4[i]
		v4[i] = nil
		v[v6.part] = nil
		activeCount -= 1

		if not v6.onFinish then
			continue
		end

		local success, result = pcall(v6.onFinish, v6)

		if not success then
			warn(result)
		end
	end

	debug.profileend()

	if activeCount <= 0 and preSimulationConnection then
		preSimulationConnection:Disconnect()
		preSimulationConnection = nil
	end

	debug.profileend()
end

local CustomProjectile = {}

function CustomProjectile.ThrowProjectile(_, position: Vector3, goal: Vector3, timeToDest: number, part, onStep, onFinish, items)
	local v5 = {
		start = position,
		goal = goal,
		lastCFrame = CFrame.new(position),
		timeToDest = timeToDest,
		elapsedTime = 0,
		alpha = 0,
		part = part,
		onStep = onStep,
		onFinish = onFinish
	}

	if items then
		for k, item in items do
			v5[k] = item
		end
	end

	v[part] = v5
	activeCount += 1

	if not preSimulationConnection then
		preSimulationConnection = RunService.PreSimulation:Connect(stepProjectiles)
	end
end

function CustomProjectile.GetActiveCount(_)
	return activeCount
end

function CustomProjectile.CalcDilatedDuration(vector3: Vector3, vector3_2: Vector3, p: number, p2: number?)
	return ProjectilePath.arcDilatedDuration(vector3, vector3_2, p, p2)
end

return CustomProjectile