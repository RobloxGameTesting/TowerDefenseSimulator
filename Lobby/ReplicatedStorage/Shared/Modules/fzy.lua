local Fzy = {}

function Fzy.has_match(value, value2, p): boolean
	if not p then
		value = string.lower(value)
		value2 = string.lower(value2)
	end

	local v = 1

	for i = 1, string.len(value) do
		local v2 = string.find(value2, value:sub(i, i), v, true)

		if not v2 then
			return false
		end

		v = v2 + 1
	end

	return true
end

local function is_lower(value)
	return value:match("%l")
end

local function is_upper(value)
	return value:match("%u")
end

local function precompute_bonus(value)
	local v = "/"
	local result = {}

	for i = 1, string.len(value) do
		local v2 = value:sub(i, i)

		if v == "/" or v == "\\" then
			result[i] = 0.9
		elseif v == "-" or v == "_" or v == " " then
			result[i] = 0.8
		elseif v == "." then
			result[i] = 0.6
		elseif v:match("%l") and v2:match("%u") then
			result[i] = 0.7
		else
			result[i] = 0
		end

		v = v2
	end

	return result
end

local function compute(value, value2, list, list2, p)
	local v = precompute_bonus(value2)
	local v2 = string.len(value)
	local v3 = string.len(value2)

	if not p then
		value = string.lower(value)
		value2 = string.lower(value2)
	end

	local v4 = {}

	for i = 1, v3 do
		v4[i] = value2:sub(i, i)
	end

	for i = 1, v2 do
		list[i] = {}
		list2[i] = {}

		local v5 = i == v2 and -0.005 or -0.01
		local v6 = value:sub(i, i)
		local v7 = -1e999

		for j = 1, v3 do
			if v6 == v4[j] then
				local v8 = -1e999

				if i == 1 then
					v8 = (j - 1) * -0.005 + v[j]
				elseif j > 1 then
					v8 = math.max(list2[i - 1][j - 1] + v[j], list[i - 1][j - 1] + 1)
				end

				list[i][j] = v8
				v7 = math.max(v8, v7 + v5)
				list2[i][j] = v7
			else
				list[i][j] = -1e999
				v7 += v5
				list2[i][j] = v7
			end
		end
	end
end

function Fzy.score(value, value2, p)
	local v = string.len(value)
	local v2 = string.len(value2)

	if v == 0 or v2 == 0 or v2 > 1024 or v2 < v then
		return -1e999
	end

	if v == v2 then
		return 1e999
	end

	local v3 = {}
	compute(value, value2, {}, v3, p)
	return v3[v][v2]
end

function Fzy.positions(value, value2, p)
	local v = string.len(value)
	local v2 = string.len(value2)

	if v == 0 or v2 == 0 or v2 > 1024 or v2 < v then
		return {}, -1e999
	end

	if v == v2 then
		local result = {}

		for i = 1, v do
			result[i] = i
		end

		return result, 1e999
	else
		local v3 = {}
		local v4 = {}
		compute(value, value2, v3, v4, p)
		local v5 = v2
		local v6 = false
		local result = {}

		for i = v, 1, -1 do
			while v5 >= 1 do
				if v3[i][v5] == -1e999 or not v6 and v3[i][v5] ~= v4[i][v5] then
					v5 -= 1
				else
					if i == 1 or v5 == 1 then
						v6 = false
					else
						v6 = v4[i][v5] == v3[i - 1][v5 - 1] + 1
					end

					result[i] = v5
					v5 -= 1
					break
				end
			end
		end

		return result, v4[v][v2]
	end
end

function Fzy.filter(p, list, p2, p3)
	local result = {}

	for i, item in ipairs(list) do
		if Fzy.has_match(p, item, p2) then
			local positions, v = Fzy.positions(p, item, p2)
			table.insert(result, { i, positions, v })
		elseif not p3 then
			table.insert(result, { i, false, -1e999 })
		end
	end

	return result
end

function Fzy.get_score_min(): number
	return -1e999
end

function Fzy.get_score_max(): number
	return 1e999
end

function Fzy.get_max_length(): number
	return 1024
end

function Fzy.get_score_floor(): number
	return -10.24
end

function Fzy.get_score_ceiling(): number
	return 1024
end

return Fzy