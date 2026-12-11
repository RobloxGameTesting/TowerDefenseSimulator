require(script.Parent.Parent:WaitForChild("luau-polyfill"))

local diffsequences = require(script.Parent.Parent:WaitForChild("diff-sequences"))

local CleanupSemantic = require(script.Parent:WaitForChild("CleanupSemantic"))
local DIFF_DELETE = CleanupSemantic.DIFF_DELETE
local DIFF_EQUAL = CleanupSemantic.DIFF_EQUAL
local DIFF_INSERT = CleanupSemantic.DIFF_INSERT
local Diff = CleanupSemantic.Diff

return function(value: string, value2: string)
	local v = 0
	local v2 = 0
	local v3 = {}

	local function fn(p: number, p2: number, p3: number)
		if v ~= p2 then
			table.insert(v3, Diff.new(DIFF_DELETE, value:sub(v + 1, p2)))
		end

		if v2 ~= p3 then
			table.insert(v3, Diff.new(DIFF_INSERT, value2:sub(v2 + 1, p3)))
		end

		v = p2 + p
		v2 = p3 + p
		table.insert(v3, Diff.new(DIFF_EQUAL, value2:sub(p3 + 1, v2)))
	end

	diffsequences(#value, #value2, function(p: number, p2: number): boolean
		return value:sub(p + 1, p + 1) == value2:sub(p2 + 1, p2 + 1)
	end, fn)

	if v ~= #value then
		table.insert(v3, Diff.new(DIFF_DELETE, value:sub(v + 1)))
	end

	if v2 ~= #value2 then
		table.insert(v3, Diff.new(DIFF_INSERT, value2:sub(v2 + 1)))
	end

	return v3
end