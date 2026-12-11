require(script.Parent.Parent:WaitForChild("luau-polyfill"))

local dedentMarkup

local function getIndentationLength(value: string)
	local v = string.match(value, "^[ ]+")

	if v == nil then
		return 0
	end

	return v:len() - v:len() % 2
end

local function dedentLine(value: string)
	return value:sub(getIndentationLength(value) + 1)
end

local function hasUnmatchedDoubleQuoteMarks(value: string): boolean
	local v = string.find(value, "\"")
	local count = 0

	while v do
		if v == 1 or string.sub(value, v - 1, v - 1) ~= "\\" then
			count += 1
		end

		v = string.find(value, "\"", v + 1)
	end

	return count % 2 ~= 0
end

local function isFirstLineOfTag(value: string): boolean
	return string.find(value, "^[ ]*<") ~= nil
end

local function dedentStartTag(list, list2): boolean
	local item = list[#list2 + 1]
	table.insert(list2, dedentLine(item))

	if string.find(item, ">") then
		return true
	end

	while #list2 < #list do
		local item2 = list[#list2 + 1]

		if hasUnmatchedDoubleQuoteMarks(item2) then
			return false
		end

		if isFirstLineOfTag(item2) then
			if not dedentMarkup(list, list2) then
				return false
			end
		else
			table.insert(list2, dedentLine(item2))

			if string.find(item2, ">") then
				return true
			end
		end
	end

	return false
end

dedentMarkup = function(list, list2): boolean
	local item = list[#list2 + 1]

	if not dedentStartTag(list, list2) then
		return false
	end

	if string.find(list[#list2], "/>") then
		return true
	end

	local v = {}
	table.insert(v, getIndentationLength(item))
	local flag = false

	while #v > 0 and #list2 < #list do
		local item2 = list[#list2 + 1]

		if isFirstLineOfTag(item2) then
			if string.find(item2, "</") then
				table.insert(list2, dedentLine(item2))
				table.remove(v)
			else
				if not dedentStartTag(list, list2) then
					return false
				end

				if not string.find(list[#list2], "/>") then
					table.insert(v, getIndentationLength(item2))
				end
			end

			flag = false
		else
			if flag then
				return false
			end

			table.insert(list2, item2:sub(v[#v] + 3))
			flag = true
		end
	end

	return #v == 0
end

local function dedentLines(list)
	local result = {}

	while #result < #list do
		local item = list[#result + 1]

		if hasUnmatchedDoubleQuoteMarks(item) then
			return nil
		end

		if isFirstLineOfTag(item) then
			if not dedentMarkup(list, result) then
				return nil
			end
		else
			table.insert(result, dedentLine(item))
		end
	end

	return result
end

return dedentLines