local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ItemDrop = {}

local GameState = require(script.Parent.GameState)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)

function ItemDrop.GetTimeToDestination(vector3: Vector3, vector3_2: Vector3)
	local v = vector3_2.Y * 2 * -0.1 - vector3.Y * -0.2 + 1

	if v < 0 then
		return 10
	end

	return -((math.sqrt(v) + 1) / -0.1)
end

function ItemDrop.GetNominalTimeToDestinationWithGV(vector3: Vector3, vector3_2: Vector3, p: number, p2: number)
	local v = vector3_2.Y * 2 * p - p * 2 * vector3.Y + p2 * p2

	if v < 0 then
		return -(p2 / p)
	end

	return -((math.sqrt(v) + p2) / p)
end

function ItemDrop.GetTimeToDestinationWithGV(vector3: Vector3, vector3_2: Vector3, p: number, p2: number)
	local nominalTimeToDestination = ItemDrop.GetNominalTimeToDestinationWithGV(vector3, vector3_2, p, p2)

	if TimeField.hasFields() then
		return TimeField.dilatedDuration(nominalTimeToDestination, function(p3)
			return (ItemDrop.StepWithGV(
				vector3,
				vector3_2,
				p3 * nominalTimeToDestination,
				p,
				p2,
				nominalTimeToDestination
			))
		end)
	end

	return nominalTimeToDestination
end

function ItemDrop.Step(vector3: Vector3, vector3_2: Vector3, value: number)
	local timeToDestination = ItemDrop.GetTimeToDestination(vector3, vector3_2)

	if timeToDestination ~= timeToDestination then
		local magnitude = (vector3 - vector3_2).Magnitude
		return vector3:Lerp(vector3_2, value / magnitude), magnitude <= value
	end

	local v = math.clamp(value, -1e999, timeToDestination)

	local x = vector3.X
	local y = vector3.Y
	local z = vector3.Z
	local x2 = vector3_2.X
	local z2 = vector3_2.Z

	local v2 = (x2 - x) / timeToDestination
	local v3 = (z2 - z) / timeToDestination

	return Vector3.new(x + v2 * v, y + v * 1 + v * -0.05 * v, z + v3 * v), timeToDestination <= v
end

function ItemDrop.StepWithGV(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, p3: number, p4: number)
	local x = vector3.X
	local y = vector3.Y
	local z = vector3.Z
	local x2 = vector3_2.X
	local z2 = vector3_2.Z

	local v = (x2 - x) / p4
	local v2 = (z2 - z) / p4

	return Vector3.new(x + v * p, y + p3 * p + p2 * 0.5 * p * p, z + v2 * p), p4 <= p
end

local v = {}

Scheduler.add("ItemDrop", RunService.PreSimulation, function(p)
	if #v == 0 then
		return
	end

	local fields = TimeField.hasFields()
	local v2 = {}
	local adornees = {}

	for _, v3 in v do
		if v3.done then
			continue
		end

		local v4 = p * v3.dtMultiplier * GameState.TimeScale

		if fields then
			local v5 = ItemDrop.StepWithGV(v3.origin, v3.destination, v3.alpha, v3.myG, v3.myV, v3.t)

			v4 *= TimeField.scaleAt(v5)
		end

		v3.alpha += v4

		local v5, done = ItemDrop.StepWithGV(v3.origin, v3.destination, v3.alpha, v3.myG, v3.myV, v3.t)
		v3.done = done

		local v6 = ItemDrop.StepWithGV(v3.origin, v3.destination, v3.alpha - p, v3.myG, v3.myV, v3.t)

		local v7 = CFrame.identity * (v3.rotationModifierFunction and v3.rotationModifierFunction(v3.alpha, v5, v6) or CFrame.identity) + v5

		if not v3.adornee then
			continue
		end

		if v3.adornee:IsA("Model") then
			v3.adornee:PivotTo(v7)
		else
			table.insert(v2, v7)
			table.insert(adornees, v3.adornee)
		end
	end

	if #v2 == 0 or #adornees == 0 or #v2 ~= #adornees then
		return
	end

	workspace:BulkMoveTo(adornees, v2, Enum.BulkMoveMode.FireCFrameChanged)
end)

function ItemDrop.Drop(origin: Vector3, destination: Vector3, adornee, value: number?, value2: number, value3: number, rotationModifierFunction, p: number?)
	local v2 = {
		origin = origin,
		destination = destination,
		adornee = adornee,
		alpha = 0,
		dtMultiplier = value or 1,
		myG = value2 or -0.1,
		myV = value3 or 1,
		done = false,
		rotationModifierFunction = rotationModifierFunction,
		t = p or ItemDrop.GetNominalTimeToDestinationWithGV(origin, destination, value2, value3)
	}

	table.insert(v, v2)

	return Promise.new(function(callback, _, callback2)
		while not v2.done do
			if callback2() then
				local index = table.find(v, v2)

				if index then
					table.remove(v, index)
				end

				return
			end

			task.wait()
		end

		callback(destination)
	end):finally(function()
		local index = table.find(v, v2)

		if index then
			table.remove(v, index)
		end

		return destination
	end)
end

return ItemDrop