--!native
local round = math.round
local object = setmetatable({}, { __index = math })

object.e = 2.718281828459
object.tau = object.pi * 2

function object.map(p, p2, p3, p4, p5)
	return (p - p2) * (p5 - p4) / (p3 - p2) + p4
end

function object.ilerp(p, p2, p3)
	return (p3 - p) / (p2 - p)
end

function object.round(p: number, value: number?)
	local v = 10 ^ (value or 0)
	return round(p * v) / v
end

function object.roundToNearest(p: number, p2: number)
	return object.round(p / p2) * p2
end

function object.getDisplayPercentages(items, callback)
	local total = 0
	local displayPercentages = {}
	local total2 = 0
	local v = {}

	for _, item in items do
		total += object.max(callback(item) or 0, 0)
	end

	if total <= 0 then
		for k in items do
			displayPercentages[k] = 0
		end
	else
		for k, item in items do
			local v2 = object.max(callback(item) or 0, 0) / total * 10000
			local floor = object.floor(v2)

			displayPercentages[k] = floor / 100
			total2 += floor

			table.insert(v, {
				index = k,
				remainder = v2 - floor
			})
		end

		table.sort(v, function(a, b): boolean
			if a.remainder == b.remainder then
				return a.index < b.index
			end

			return a.remainder > b.remainder
		end)

		for i = 1, 10000 - total2 do
			local v2 = v[i]

			if not v2 then
				break
			end

			local index = v2.index
			displayPercentages[index] += 0.01
		end
	end

	return displayPercentages
end

function object.deltaAngle(p: number, p2: number)
	local v = (p2 - p) % object.tau

	if object.pi < v then
		return v - object.tau
	end

	return v
end

function object.rotate(vector3: Vector3, p: number)
	local sin = object.sin(p)
	local cos = object.cos(p)

	return Vector2.new(vector3.X * cos + vector3.Y * sin, -vector3.X * sin + vector3.Y * cos)
end

function object.side(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3)
	return -((vector3_2.X - vector3.X) * (vector3_3.Y - vector3.Y) - (vector3_2.Y - vector3.Y) * (vector3_3.X - vector3.X))
end

function object.lerp(p, p2, p3)
	return p + (p2 - p) * p3
end

function object.format(p: number)
	local v = tostring(p)

	if #v >= 10 then
		return v:sub(0, #v - 9) .. "." .. v:sub(#v - 7, #v - 7) .. "B+"
	end

	if #v >= 7 then
		return v:sub(0, #v - 6) .. "." .. v:sub(#v - 5, #v - 5) .. "M+"
	end

	if #v >= 4 then
		return v:sub(0, #v - 3) .. "." .. v:sub(#v - 2, #v - 2) .. "K+"
	end

	return (tostring(p))
end

function object.sigmoidCurve(p: number, p2: number, p3: number, p4: number)
	return p2 / ((p3 / p - 1) ^ p4 + 1)
end

function object.linearCurve(p: number, p2: number, p3: number)
	return p2 / p3 * p
end

function object.wrap(p: number, p2: number)
	while p2 < p do
		p -= p2
	end

	return p
end

function object.hash(value: string)
	local v = 5381

	for i = 1, #value do
		v = object.fmod(v * 32 + v + string.byte(value, i), 2147483648)
	end

	return v
end

function object.isNan(p: number): boolean
	return p ~= p
end

function object.isInfinity(p: number): boolean
	return p == object.huge or p == -object.huge
end

function object.isValid(...): boolean
	for _, v in ipairs({ ... }) do
		if object.isNan(v) or object.isInfinity(v) then
			return false
		end
	end

	return true
end

function object.distribute(p: number, p2: number, p3: number?)
	local result = {}
	local count = 0

	for _ = 1, p2 do
		if p3 and not (object.random() < p3) then
			count += 1
			table.insert(result, -1)
		else
			table.insert(result, 0)
		end
	end

	if count == 0 then
		result[object.random(1, p2)] = p
		return result
	end

	local v = {}

	for _ = 1, count - 1 do
		table.insert(v, object.random(0, p))
	end

	table.sort(v)
	table.insert(v, 1, 0)
	table.insert(v, p)
	local v2 = 1

	for i = 1, p2 do
		if result[i] ~= -1 then
			continue
		end

		result[i] = v[v2 + 1] - v[v2]
		v2 += 1
	end

	return result
end

return object