local MovementPrediction = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local function flatten(vector3: Vector3, flag: boolean?) -- 3 equivalent calls inferred from this helper
	if flag then
		return (Vector3.new(vector3.X, 0, vector3.Z))
	end

	return vector3
end

local function getTargetPosition(data) -- 1 equivalent call inferred from this helper
	local part = data.Part

	return if part then part.Position else data.Position
end

local function getTargetPathVelocity(object)
	local v

	if typeof(object.Speed) == "number" then
		v = object.Speed
	else
		v = not object.GetWalkSpeed and 0 or object:GetWalkSpeed()
	end

	local targetPathVelocity = object.Stopped and 0 or v

	if object.Reverse then
		targetPathVelocity = -targetPathVelocity
	end

	if typeof(object.ForceSpeed) == "number" then
		targetPathVelocity += object.ForceSpeed
	end

	return targetPathVelocity
end

function MovementPrediction.predict(data, vector3: Vector3, value: number, value2: number?, flag: boolean?)
	local targetPosition = getTargetPosition(data) -- inferred equivalent call

	if not data.Path or data.ForcePosition then
		return targetPosition
	end

	local targetPathVelocity = getTargetPathVelocity(data)

	if targetPathVelocity == 0 then
		return targetPosition
	end

	local v = math.max(value or 0, 0.001)
	local v2 = value2 or 0
	local pathDistance = data.PathDistance
	vector3 = flatten(vector3, flag) -- inferred equivalent call
	local y = data.Path:GetScalar(pathDistance).Y
	local v3 = (vector3 - flatten(targetPosition, flag)).Magnitude / v + v2 -- inferred equivalent call
	local v4 = targetPosition

	for _ = 1, 4 do
		local v5 = pathDistance + targetPathVelocity * v3
		local scalar = data.Path:GetScalar(v5)
		v4 = Vector3.new(scalar.X, targetPosition.Y + (scalar.Y - y), scalar.Z)
		v3 = (vector3 - flatten(v4, flag)).Magnitude / v + v2 -- inferred equivalent call
	end

	return v4
end

function MovementPrediction.predictTowerProjectile(p, vector3: Vector3, p2: number, value: number?, flag: boolean?)
	local v = 1 / 15 * GameState.TimeScale
	return MovementPrediction.predict(p, vector3, p2, (value or 0) + v, flag)
end

return MovementPrediction