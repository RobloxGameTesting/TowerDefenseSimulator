local GJK = {}
GJK.__index = GJK

local function tripleProduct(p, p2, vector) -- 3 equivalent calls inferred from this helper
	return p2 * vector:Dot(p) - p * vector:Dot(p2)
end

local function containsOrigin(_, list, _)
	local item = list[#list]
	local v = -item
	local vector

	if #list == 4 then
		local item2 = list[3]
		local item3 = list[2]
		local item4 = list[1]
		local vector2 = item2 - item
		local vector3 = item3 - item
		local vector4 = item4 - item
		vector = vector2:Cross(vector3)
		local vector5 = vector3:Cross(vector4)
		local vector6 = vector4:Cross(vector2)

		vector = vector:Dot(vector4) > 0 and -vector or vector
		vector5 = vector5:Dot(vector2) > 0 and -vector5 or vector5
		vector6 = vector6:Dot(vector3) > 0 and -vector6 or vector6

		if vector:Dot(v) > 0 then
			table.remove(list, 1)

			return false, vector
		end

		if vector5:Dot(v) > 0 then
			table.remove(list, 2)
			vector = vector5
			return false, vector
		elseif vector6:Dot(v) > 0 then
			table.remove(list, 3)
			vector = vector6
			return false, vector
		else
			return true
		end
	elseif #list == 3 then
		local item2 = list[2]
		local item3 = list[1]
		local vector2 = item2 - item
		local v2 = item3 - item

		local vector3 = vector2:Cross(v2)
		vector = tripleProduct(v2, vector2, vector2).Unit -- inferred equivalent call
		local unit = tripleProduct(vector2, v2, v2).Unit -- inferred equivalent call

		if vector:Dot(v) > 0 then
			table.remove(list, 1)

			return false, vector
		end

		if unit:Dot(v) > 0 then
			table.remove(list, 2)
			vector = unit
		else
			if item - item ~= Vector3.new(0, 0, 0) then
				return true
			end

			vector = vector3:Dot(v) > 0 and vector3 or -vector3
		end

		return false, vector
	else
		local v2 = list[1] - item
		vector = tripleProduct(v2, v, v2).Unit -- inferred equivalent call

		return false, vector
	end
end

function GJK.new(setA, setB, centroidA, centroidB, supportA, supportB)
	local self = setmetatable({}, GJK)

	self.SetA = setA
	self.SetB = setB
	self.CentroidA = centroidA
	self.CentroidB = centroidB
	self.SupportA = supportA
	self.SupportB = supportB

	return self
end

function GJK.IsColliding(data): boolean
	local unit = (data.CentroidA - data.CentroidB).Unit
	local v = { data.SupportA(data.SetA, unit) - data.SupportB(data.SetB, -unit) }

	local v2 = -unit

	for _ = 1, 20 do
		table.insert(v, data.SupportA(data.SetA, v2) - data.SupportB(data.SetB, -v2))

		if v[#v]:Dot(v2) <= 0 then
			return false
		end

		local v3
		v3, v2 = containsOrigin(data, v, v2)

		if v3 then
			return true
		end
	end

	return false
end

return GJK