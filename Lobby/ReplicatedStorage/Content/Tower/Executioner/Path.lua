local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ArcPath = require(ReplicatedStorage.Shared.Modules.ArcPath)
local ExecutionerTiming = require(ReplicatedStorage.Shared.Modules.ExecutionerTiming)
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)

local Path = {}
Path.Windup = ExecutionerTiming.Windup
Path.Catch = ExecutionerTiming.Catch

function Path.direction(vector3: Vector3, vector3_2: Vector3)
	if vector3.Magnitude > 0.0001 then
		return vector3.Unit
	end

	return vector3_2
end

function Path.contactDirection(vector: Vector3, p: number, p2: number, flag: boolean, p3: number)
	local v = vector:Cross(Vector3.new(0, 1, 0)) * p3 * (p % 2 == 0 and 1 or -1)
	return Path.direction(v + (not flag and Vector3.new(0, 0, 0) or vector * p2 * 0.65), vector)
end

function Path.build(data)
	return ArcPath.new(data.Points, data.StartDirection, data.EndDirection, {
		Resolution = 200,
		ArcAngleStep = 0.05
	})
end

function Path.describe(vector3: Vector3, vector: Vector3, vector3_2: Vector3, vector3_3: Vector3, startTime: number, p: number, flag: boolean, vector3_4: Vector3)
	local points = { vector3, vector3_2 }
	local vector2 = vector3_2 - vector3

	if vector2.Magnitude < 0.1 then
		local vector4 = Path.direction(vector:Cross(Vector3.new(0, 1, 0)), vector3_4)

		if vector4:Dot(vector3_4) < 0 then
			vector4 = -vector4
		end

		local v = math.max(p * (flag and 0.3 or 0.12), 1)
		points = {
			vector3,
			vector3 + (vector + vector4) * v,
			vector3 + vector4 * v * 2,
			vector3 + (-vector + vector4) * v,
			vector3_2
		}
	elseif flag then
		local vector4 = Path.direction(vector2:Cross(Vector3.new(0, 1, 0)), vector3_4)

		if vector4:Dot(vector3_4) < 0 then
			vector4 = -vector4
		end

		table.insert(points, 2, (vector3 + vector3_2) * 0.5 + vector4 * math.max(p * 0.3, 2))
	end

	local v = {
		Points = points,
		StartDirection = Path.direction(vector, Vector3.new(1, 0, 0)),
		EndDirection = Path.direction(vector3_3, vector),
		StartTime = startTime,
		Duration = 0,
		Phase = flag and "Returning" or "Flying"
	}

	local v2 = Path.build(v)
	local v3 = math.max(p, 0.1) / ExecutionerTiming.MaxFlightTime

	local v4 = v2.Length / v3
	local v5

	if flag then
		v5 = ExecutionerTiming.MaxReturnTime
	else
		v5 = ExecutionerTiming.MaxFlightTime
	end

	v.Duration = math.clamp(v4, flag and 0.12 or 0.08, v5)

	if TimeField.hasFields() then
		Path.dilate(v, v2, TimeField.scaleAt)
	end

	return v, v2
end

function Path:dilate(object, callback)
	local v = table.create(16)
	local v2 = nil
	local v3 = true
	local total = 0

	for i = 1, 16 do
		local v4 = callback(object:get((i - 0.5) / 16))
		v2 = v2 or v4
		v3 = v3 and v4 == v2
		total += 1 / v4
		v[i] = total
	end

	if v3 and v2 == 1 then
		return
	end

	self.Duration = self.Duration * total / 16

	if v3 then
		return
	end

	local warp = table.create(15)

	for i = 1, 15 do
		warp[i] = math.round(v[i] / total * 1000) / 1000
	end

	self.Warp = warp
end

local function unwarp(warp, p: number)
	local v = #warp + 1
	local v2 = 0

	for i = 1, v - 1 do
		local item = warp[i]

		if p < item then
			return (i - 1 + (p - v2) / (item - v2)) / v
		end

		v2 = item
	end

	if v2 < 1 then
		return (v - 1 + (p - v2) / (1 - v2)) / v
	end

	return 1
end

function Path.evaluate(data, object, p: number)
	local v = math.clamp((p - data.StartTime) / data.Duration, 0, 1)

	if data.Warp then
		v = unwarp(data.Warp, v)
	end

	return object:get(v), Path.direction(object:getDirection(v), data.StartDirection)
end

function Path.isNewer(p, p2)
	local v = not p2

	if v then
		return v
	end

	if p.ThrowId > p2.ThrowId then
		return true
	elseif p.ThrowId == p2.ThrowId then
		return p.Revision > p2.Revision
	else
		return false
	end
end

function Path.activeCurve(list, p: number)
	for k, item in list do
		if p < item.StartTime + item.Duration then
			return item, k
		end
	end

	return list[#list], #list
end

return Path