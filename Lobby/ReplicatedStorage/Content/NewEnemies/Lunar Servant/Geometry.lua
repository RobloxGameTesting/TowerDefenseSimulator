local Geometry = {}

local function planar(vector3: Vector3) -- 6 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function planarDistance(vector3: Vector3, vector3_2: Vector3) -- 5 equivalent calls inferred from this helper
	return (planar(vector3) - planar(vector3_2)).Magnitude -- inferred equivalent call
end

function Geometry.inCircle(vector3: Vector3, vector3_2: Vector3, p: number): boolean
	return planarDistance(vector3, vector3_2) <= p -- inferred equivalent call
end

function Geometry.distanceToSegment(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3)
	local vector = planar(vector3_3) - planar(vector3_2) -- inferred equivalent call

	local dot = vector:Dot(vector)

	if dot < 1e-6 then
		return planarDistance(vector3, vector3_2) -- inferred equivalent call
	end

	return planarDistance( -- inferred equivalent call
		vector3,
		vector3_2:Lerp(vector3_3, (math.clamp((planar(vector3) - planar(vector3_2)):Dot(vector) / dot, 0, 1))) -- inferred equivalent call
	)
end

function Geometry.chain(vector3: Vector3, items, p: number, p2: number, p3: number)
	local v = {}
	local v2 = 1e999

	for k, item in items do
		if not Geometry.inCircle(item, vector3, p) then
			continue
		end

		local v3 = { [k] = true }
		local vector3_2 = planarDistance(vector3, item) -- inferred equivalent call
		local v4 = { k }

		while #v4 < p3 do
			local item2 = items[v4[#v4]]
			local v5 = 1e999
			local v6 = nil

			for k2, item3 in items do
				local magnitude = planarDistance(item2, item3) -- inferred equivalent call

				if v3[k2] or not (magnitude <= p2) or not (magnitude < v5) then
					continue
				end

				v6 = k2
				v5 = magnitude
			end

			if not v6 then
				break
			end

			v3[v6] = true
			table.insert(v4, v6)
			vector3_2 += v5
		end

		if not (#v4 > #v or #v4 == #v and vector3_2 < v2) then
			continue
		end

		v2 = vector3_2
		v = v4
	end

	return v
end

function Geometry.flightTime(data)
	return #data.bounces * data.hopTime + data.returnTime
end

function Geometry.strikeTime(p, p2: number)
	return p2 * p.hopTime
end

function Geometry.spawnTime(p: number, p2: number, p3: number)
	return p + (p3 - 1) * p2
end

function Geometry.leg(data, p: number)
	local bounces = data.bounces
	local v = math.max(p, 0)
	local v2 = math.floor(v / data.hopTime)

	if not (v2 < #bounces) then
		local v3 = (v - Geometry.strikeTime(data, #bounces)) / data.returnTime
		return bounces[#bounces], data.origin, (math.clamp(v3, 0, 1))
	end

	local v3

	if v2 == 0 then
		v3 = data.origin
	else
		v3 = bounces[v2]
	end

	return v3, bounces[v2 + 1], v / data.hopTime - v2
end

function Geometry.staffPosition(p, p2: number)
	local leg, v, v2 = Geometry.leg(p, p2)
	return leg:Lerp(v, v2)
end

function Geometry.route(p, p2: number, p3: number)
	local result = { Geometry.staffPosition(p, p2) }

	for k, bounce in p.bounces do
		local strikeTime = Geometry.strikeTime(p, k)

		if p2 < strikeTime and strikeTime < p3 then
			table.insert(result, bounce)
		end
	end

	table.insert(result, Geometry.staffPosition(p, p3))
	return result
end

function Geometry.formation(items, value: number, max: number, p: number, p2: number)
	local total = 0

	for _, item in items do
		total += item.Count
	end

	local v = (total - 1) / 2 * p

	if v * 2 < max then
		value = math.clamp(value, v, max - v)
	end

	local count = 0
	local result = {}

	for _, item in items do
		for _ = 1, item.Count do
			count += 1
			local v2 = {
				name = item.Name,
				distance = math.clamp(value + ((total + 1) / 2 - count) * p, 0, max),
				offset = 0
			}
			local offset

			if count % 2 == 1 then
				offset = -p2
			else
				offset = p2
			end

			v2.offset = offset
			table.insert(result, v2)
		end
	end

	return result
end

return Geometry