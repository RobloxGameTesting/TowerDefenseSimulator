require(script.Parent.Parent:WaitForChild("luau-polyfill"))

local fn
local fn2

local sub = string.sub
local byte = string.byte
local match = string.match
local find = string.find
local max = math.max
local min = math.min
local floor = math.floor
local insert = table.insert
local remove = table.remove

local class = {}
class.__index = class
function class.new(p: number, p2: string)
	return (setmetatable({ p, p2 }, class))
end

local function _diff_commonPrefix(value: string, value2: string)
	if #value == 0 or #value2 == 0 or byte(value, 1, 1) ~= byte(value2, 1, 1) then
		return 0
	end

	local v = min(#value, #value2)
	local v2 = v
	local v3 = 1
	local v4 = 1

	while v3 < v2 do
		if sub(value, v4, v2) == sub(value2, v4, v2) then
			v4 = v2
			v3 = v4
		else
			v = v2
		end

		v2 = floor(v3 + (v - v3) / 2)
	end

	return v2
end

local function _diff_commonSuffix(value: string, value2: string)
	if #value == 0 or #value2 == 0 or byte(value, -1) ~= byte(value2, -1) then
		return 0
	end

	local v = min(#value, #value2)
	local v2 = v
	local v3 = 1
	local v4 = 1

	while v3 < v2 do
		if sub(value, -v2, -v4) == sub(value2, -v2, -v4) then
			v4 = v2
			v3 = v4
		else
			v = v2
		end

		v2 = floor(v3 + (v - v3) / 2)
	end

	return v2
end

local function _diff_commonOverlap(value: string, value2: string)
	local count = #value
	local count2 = #value2

	if count == 0 or count2 == 0 then
		return 0
	end

	if count2 < count then
		value = sub(value, count - count2 + 1)
	elseif count < count2 then
		value2 = sub(value2, 1, count)
	end

	local v = min(count, count2)

	if value == value2 then
		return v
	end

	local v2 = 1
	local v3 = 0

	while true do
		local v4 = find(value2, sub(value, v - v2 + 1), 1, true)

		if v4 == nil then
			return v3
		end

		local v5 = v2 + (v4 - 1)

		if v4 == 1 then
			v2 = v5 + 1
			v3 = v5
		elseif sub(value, v - v5 + 1) == sub(value2, 1, v5) then
			v2 = v5 + 1
			v3 = v5
		else
			v2 = v5
		end
	end
end

local function diff_cleanupSemantic(list)
	local v = 1
	local total = 0
	local v2 = nil
	local v3 = 0
	local v4 = 0
	local total2 = 0
	local v5 = {}
	local v6 = 0
	local flag = false

	while list[v] do
		if list[v][1] == 0 then
			v6 += 1
			v5[v6] = v

			v2 = list[v][2]
			v4 = total
			v3 = total2
			total = 0
			total2 = 0
		else
			if list[v][1] == 1 then
				total2 += #list[v][2]
			else
				total += #list[v][2]
			end

			if v2 and #v2 <= max(v3, v4) and #v2 <= max(total2, total) then
				insert(list, v5[v6], class.new(-1, v2))

				list[v5[v6] + 1][1] = 1

				v6 = v6 - 1 - 1
				v = v6 > 0 and v5[v6] or 0
				total = 0
				v2 = nil
				v3 = 0
				v4 = 0
				total2 = 0
				flag = true
			end
		end

		v += 1
	end

	if flag then
		fn2(list)
	end

	fn(list)
	local v7 = 2

	while list[v7] do
		if list[v7 - 1][1] == -1 and list[v7][1] == 1 then
			local v8 = list[v7 - 1][2]
			local v9 = list[v7][2]
			local v10 = _diff_commonOverlap(v8, v9)
			local v11 = _diff_commonOverlap(v9, v8)

			if v11 <= v10 then
				if #v8 / 2 <= v10 or #v9 / 2 <= v10 then
					insert(list, v7, class.new(0, (sub(v9, 1, v10))))
					local item = list[v7 - 1]
					item[2] = sub(v8, 1, #v8 - v10)
					local item2 = list[v7 + 1]
					item2[2] = sub(v9, v10 + 1)
					v7 += 1
				end
			elseif #v8 / 2 <= v11 or #v9 / 2 <= v11 then
				insert(list, v7, class.new(0, (sub(v8, 1, v11))))
				local v12 = v7 - 1
				list[v12] = { 1, (sub(v9, 1, #v9 - v11)) }
				local v13 = v7 + 1
				list[v13] = { -1, (sub(v8, v11 + 1)) }
				v7 += 1
			end

			v7 += 1
		end

		v7 += 1
	end
end

local function _diff_cleanupSemanticScore(value: string, value2: string): number
	if #value == 0 or #value2 == 0 then
		return 6
	end

	local v = sub(value, -1)
	local v2 = sub(value2, 1, 1)
	local v3 = match(v, "%W")
	local v4 = match(v2, "%W")
	local v5 = v3 and match(v, "%s")
	local v6 = v4 and match(v2, "%s")
	local v7 = v5 and match(v, "%c")
	local v8 = v6 and match(v2, "%c")
	local v9 = v7 and match(value, "\n\r?\n$")
	local v10 = v8 and match(value2, "^\r?\n\r?\n")

	if v9 or v10 then
		return 5
	end

	if v7 or v8 then
		return 4
	end

	if v3 and not v5 and v6 then
		return 3
	end

	if v5 or v6 then
		return 2
	end

	return if v3 or v4 then 1 else 0
end

fn = function(list)
	local v = 2

	while list[v + 1] do
		local item = list[v - 1]
		local item2 = list[v + 1]

		if item[1] == 0 and item2[1] == 0 then
			local item3 = list[v]

			local v2 = item[2]
			local v3 = item3[2]
			local v4 = item2[2]

			local v5 = _diff_commonSuffix(v2, v3)

			if v5 > 0 then
				local v6 = sub(v3, -v5)
				v2 = sub(v2, 1, -v5 - 1)
				v3 = v6 .. sub(v3, 1, -v5 - 1)
				v4 = v6 .. v4
			end

			local v6 = _diff_cleanupSemanticScore(v2, v3) + _diff_cleanupSemanticScore(v3, v4)
			local v7 = v4
			local v8 = v3
			local v9 = v2

			while byte(v3, 1) == byte(v4, 1) do
				v2 ..= sub(v3, 1, 1)
				v3 = sub(v3, 2) .. sub(v4, 1, 1)
				v4 = sub(v4, 2)
				local v10 = _diff_cleanupSemanticScore(v2, v3) + _diff_cleanupSemanticScore(v3, v4)

				if not (v6 <= v10) then
					continue
				end

				v7 = v4
				v8 = v3
				v9 = v2
				v6 = v10
			end

			if item[2] ~= v9 then
				if #v9 > 0 then
					list[v - 1][2] = v9
				else
					remove(list, v - 1)
					v -= 1
				end

				list[v][2] = v8

				if #v7 > 0 then
					list[v + 1][2] = v7
				else
					remove(list, v + 1)
					v -= 1
				end
			end
		end

		v += 1
	end
end

fn2 = function(list)
	list[#list + 1] = class.new(0, "")
	local v = 1
	local count = 0
	local count2 = 0
	local v2 = ""
	local v3 = ""

	while list[v] do
		local v4 = list[v][1]

		if v4 == 1 then
			count2 += 1
			v2 ..= list[v][2]
			v += 1
		elseif v4 == -1 then
			count += 1
			v3 ..= list[v][2]
			v += 1
		elseif v4 == 0 then
			if count + count2 > 1 then
				if count > 0 and count2 > 0 then
					local v5 = _diff_commonPrefix(v2, v3)

					if v5 > 0 then
						local v6 = v - count - count2

						if v6 > 1 and list[v6 - 1][1] == 0 then
							list[v6 - 1][2] = list[v6 - 1][2] .. sub(v2, 1, v5)
						else
							insert(list, 1, class.new(0, (sub(v2, 1, v5))))
							v += 1
						end

						v2 = sub(v2, v5 + 1)
						v3 = sub(v3, v5 + 1)
					end

					local v6 = _diff_commonSuffix(v2, v3)

					if v6 ~= 0 then
						local item = list[v]
						item[2] = sub(v2, -v6) .. list[v][2]
						v2 = sub(v2, 1, -v6 - 1)
						v3 = sub(v3, 1, -v6 - 1)
					end
				end

				local v5 = v - count - count2

				for _ = 1, count + count2 do
					remove(list, v5)
				end

				if #v3 > 0 then
					insert(list, v5, class.new(-1, v3))
					v5 += 1
				end

				if #v2 > 0 then
					insert(list, v5, class.new(1, v2))
					v5 += 1
				end

				v = v5 + 1
			elseif v > 1 and list[v - 1][1] == 0 then
				list[v - 1][2] = list[v - 1][2] .. list[v][2]
				remove(list, v)
			else
				v += 1
			end

			count = 0
			count2 = 0
			v2 = ""
			v3 = ""
		end
	end

	if list[#list][2] == "" then
		list[#list] = nil
	end

	local v4 = 2
	local flag = false

	while v4 < #list do
		local item = list[v4 - 1]
		local item2 = list[v4 + 1]

		if item[1] == 0 and item2[1] == 0 then
			local item3 = list[v4]
			local v5 = item3[2]
			local v6 = item[2]
			local v7 = item2[2]

			if #v6 == 0 then
				remove(list, v4 - 1)
				flag = true
			elseif sub(v5, -#v6) == v6 then
				item3[2] = v6 .. sub(v5, 1, -#v6 - 1)
				item2[2] = v6 .. item2[2]
				remove(list, v4 - 1)
				flag = true
			elseif sub(v5, 1, #v7) == v7 then
				item[2] = v6 .. v7
				item3[2] = sub(v5, #v7 + 1) .. v7
				remove(list, v4 + 1)
				flag = true
			end
		end

		v4 += 1
	end

	if flag then
		return fn2(list)
	end
end

return {
	Diff = class,
	DIFF_EQUAL = 0,
	DIFF_DELETE = -1,
	DIFF_INSERT = 1,
	cleanupSemantic = diff_cleanupSemantic,
	_diff_commonPrefix = _diff_commonPrefix,
	_diff_commonSuffix = _diff_commonSuffix,
	_diff_commonOverlap = _diff_commonOverlap,
	_diff_cleanupMerge = fn2,
	_diff_cleanupSemanticLossless = fn
}