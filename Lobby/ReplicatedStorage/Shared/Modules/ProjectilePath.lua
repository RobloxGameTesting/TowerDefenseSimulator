local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)

local ProjectilePath = {}

local function startOf(p) -- 4 equivalent calls inferred from this helper
	local start = p.Start
	return if typeof(start) == "CFrame" then start.Position else start
end

function ProjectilePath.quadBezier(p: number, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3)
	return (1 - p) ^ 2 * vector3 + (1 - p) * 2 * p * vector3_2 + p ^ 2 * vector3_3
end

function ProjectilePath.throwMid(p)
	local v = startOf(p) -- inferred equivalent call
	local magnitude = (v - p.End).Magnitude
	return (v + p.End) / 2 + Vector3.new(0, magnitude / p.Gravity, 0)
end

function ProjectilePath.throwPosition(p: number, p2, vector3: Vector3?)
	if p2.Type == "Curve" then
		return ProjectilePath.quadBezier(p, startOf(p2), vector3, p2.End) -- inferred equivalent call
	end

	return Math.lerp(startOf(p2), p2.End, p) -- inferred equivalent call
end

function ProjectilePath.throwPositionAt(p, p2: number)
	local v

	if p.Type == "Curve" then
		v = ProjectilePath.throwMid(p)
	end

	return ProjectilePath.throwPosition(p2, p, v)
end

function ProjectilePath.throwDuration(p)
	return (startOf(p) - p.End).Magnitude / p.Speed -- inferred equivalent call
end

function ProjectilePath.throwDilatedDuration(p)
	local v = ProjectilePath.throwDuration(p)

	if not TimeField.hasFields() then
		return v
	end

	local v2

	if p.Type == "Curve" then
		v2 = ProjectilePath.throwMid(p)
	else
		v2 = nil
	end

	return TimeField.dilatedDuration(v, function(p2)
		return ProjectilePath.throwPosition(p2, p, v2)
	end)
end

function ProjectilePath.arcPosition(vector3: Vector3, vector3_2: Vector3, p: number, p2: number?)
	local lerped = vector3:Lerp(vector3_2, p)

	if p2 == nil or p2 == 0 then
		return lerped
	end

	return lerped + Vector3.new(0, 1, 0) * (Math.sin(p * Math.pi) * p2)
end

function ProjectilePath.arcDilatedDuration(vector3: Vector3, vector3_2: Vector3, p: number, p2: number?)
	if TimeField.hasFields() then
		return TimeField.dilatedDuration(p, function(p3)
			return ProjectilePath.arcPosition(vector3, vector3_2, p3, p2)
		end)
	end

	return p
end

return ProjectilePath