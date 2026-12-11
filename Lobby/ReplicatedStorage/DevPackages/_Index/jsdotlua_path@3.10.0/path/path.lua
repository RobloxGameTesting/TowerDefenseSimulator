require(script.Parent.Parent:WaitForChild("luau-polyfill"))

local v = { env = {}, cwd = 0 }
local function cwd(): string -- 1 equivalent call inferred from this helper
	return ""
end

v.cwd = cwd

local class = {}
class.__index = class

function class.new()
	return (setmetatable({}, class))
end

function class:initialize(root: string, sep: string)
	self.root = root
	self.sep = sep
end

function class:getRoot(_)
	return self.root
end

function class.getSep(p)
	return p.sep
end

function class:pathsEqual(p: string, p2: string): boolean
	return p == p2
end

function class:_splitPath(p: string)
	local v2 = self:normalizeSeparators(p)
	local v3

	if self:isAbsolute(v2) or self:isDriveRelative(v2) then
		v3 = self:getRoot(v2)
		v2 = v2:sub(v3:len() + 1)
	else
		v3 = ""
	end

	local match = v2:match("[" .. self.sep .. "]*$")

	if match then
		v2 = v2:sub(1, -match:len() - 1)
	end

	local v4 = v2:match("[^" .. self.sep .. "]+$") or ""
	v2 = v4 and v2:sub(1, -v4:len() - 1) or v2
	return v3, v2, v4
end

function class:_normalizeArray(list, flag: boolean)
	local v2 = 0

	for i = #list, 1, -1 do
		local item = list[i]

		if item == "." then
			table.remove(list, i)
		elseif item == ".." then
			table.remove(list, i)
			v2 += 1
		elseif v2 > 0 then
			table.remove(list, i)
			v2 -= 1
		end
	end

	if flag then
		while v2 > 0 do
			table.insert(list, 1, "..")
			v2 -= 1
		end
	end
end

function class:_splitBySeparators(value: string)
	local result = {}

	for k in value:gmatch("[^" .. self.sep .. "]+") do
		result[#result + 1] = k
	end

	return result
end

function class:normalize(p: string)
	local separators = self:normalizeSeparators(p)
	local absolute = self:isAbsolute(separators)
	local v2

	if absolute then
		v2 = self:getRoot(separators) or nil
	end

	local v3 = separators:sub(#separators) == self.sep

	if v2 then
		separators = separators:sub(v2:len() + 1)
	end

	local splitBySeparators = self:_splitBySeparators(separators)
	self:_normalizeArray(splitBySeparators, not absolute)
	local v4 = table.concat(splitBySeparators, self.sep)

	if #v4 == 0 then
		return if absolute then v2 else "."
	end

	if v3 then
		v4 ..= self.sep
	end

	if absolute then
		return v2 .. v4
	end

	return v4
end

function class:_filterparts(list)
	local result = {}

	for _, item in ipairs(list) do
		if item and item ~= "" then
			table.insert(result, item)
		end
	end

	for i, v2 in ipairs(result) do
		if i > 1 then
			while v2:sub(1, 1) == self.sep do
				v2 = v2:sub(2)
			end
		end

		if i < #result then
			while v2:sub(#v2) == self.sep do
				v2 = v2:sub(1, #v2 - 1)
			end
		end

		result[i] = v2
	end

	return result
end

function class:_rawjoin(list)
	return table.concat(list, self.sep)
end

function class:_filteredjoin(...)
	local v2 = { ... }

	for i, v3 in ipairs(v2) do
		v2[i] = self:normalizeSeparators(v3)
	end

	local filterparts = self:_filterparts(v2)
	return self:_rawjoin(filterparts), filterparts
end

function class:join(...)
	return self:normalize((self:_filteredjoin(...)))
end

function class:resolve(...)
	local v2 = { ... }
	local v3 = nil
	local v4 = cwd() -- inferred equivalent call
	local v5 = false

	for i = #v2, 1, -1 do
		local v6 = v2[i]

		if not (v6 and v6 ~= "") then
			continue
		end

		local v7 = v3 and self:getRoot(v6)

		if self:isDriveRelative(v6) then
			v7 = v7 or self:getRoot(v6)
			v3 = v3 or v7
			v6 = v6:sub(v7:len() + 1)
		end

		if not (not v7 or v3:sub(1, 2) == v7:sub(1, 2)) then
			continue
		end

		v4 = self:join(self:normalize(v6), v4)

		if self:isAbsolute(v4) then
			v5 = true
			break
		end
	end

	if not v5 then
		if v3 then
			local v6 = v.env["=" .. v3]

			if v6 and self:pathsEqual(v6:sub(1, 2), v3) then
				v4 = self:join(v6, v4)
			else
				v4 = self:join(v3, v4)
			end
		else
			v4 = self:join("", v4)
		end
	end

	local match = v4:match("[" .. self.sep .. "]*$")

	if match then
		return (v4:sub(1, -match:len() - 1))
	end

	return v4
end

function class:_commonParts(...)
	local v2 = {}
	local result = {}

	for _, v3 in ipairs({ ... }) do
		table.insert(v2, self:_splitBySeparators(v3))
	end

	for i = 1, #v2[1] do
		local v3 = v2[1][i]

		for j = 2, #v2 do
			if not self:pathsEqual(v3, v2[j][i]) then
				return result
			end
		end

		table.insert(result, v3)
	end

	return result
end

function class:relative(p: string, p2: string)
	local splitPath, v2, v3 = self:_splitPath(p)
	local splitPath2, v4, v5 = self:_splitPath(p2)

	if not self:pathsEqual(splitPath, splitPath2) then
		return p2
	end

	local v6 = v2 .. v3
	local v7 = v4 .. v5
	local commonParts = self:_commonParts(v6, v7)
	local splitBySeparators = self:_splitBySeparators(v6)
	local splitBySeparators2 = self:_splitBySeparators(v7)

	local v8 = {}

	if #commonParts > 0 then
		for _ = #commonParts, #splitBySeparators - 1 do
			table.insert(v8, "..")
		end
	end

	for i = #commonParts + 1, #splitBySeparators2 do
		table.insert(v8, splitBySeparators2[i])
	end

	return self:_rawjoin(v8)
end

function class:dirname(p: string)
	local separators = self:normalizeSeparators(p)

	if separators:sub(separators:len()) == self.sep then
		separators = separators:sub(1, -2)
	end

	local splitPath, v2 = self:_splitPath(separators)

	if #v2 > 0 then
		return splitPath .. v2:sub(1, #v2 - 1)
	end

	return if #splitPath > 0 then splitPath else "."
end

function class:basename(p: string, value: string?)
	local _, _, v2 = self:_splitPath(p)

	if value then
		local v3 = v2:find(value:gsub(".", ".") .. "$")

		if v3 then
			return (v2:sub(1, v3 - 1))
		end
	end

	return v2
end

function class:extname(p: string)
	local basename = self:basename(p)

	if basename == ".." then
		return ""
	end

	return basename:match(".(%.[^.]*)$") or ""
end

function class:isDriveRelative(): boolean
	return false
end

function class:isAbsolute(value: string): boolean
	return value:sub(1, self.root:len()) == self.root
end

function class:normalizeSeparators(p: string)
	return p
end

return { Path = class }