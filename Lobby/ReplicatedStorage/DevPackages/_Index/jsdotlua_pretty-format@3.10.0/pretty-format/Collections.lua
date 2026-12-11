local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local object = luaupolyfill.Object
local array = luaupolyfill.Array
require(script.Parent:WaitForChild("Types"))
local Collections = {}

function Collections.printTableEntries(p, data, p2: string, p3: number, p4, callback, value: string?)
	local v = value or ": "
	local v2 = ""

	local sorted = array.sort(
		object.keys(p),
		(data.compareKeys == nil or data.compareKeys == object.None) and function(p5, p6): number
			if type(p5) .. tostring(p5) < type(p6) .. tostring(p6) then
				return -1
			end

			if type(p5) .. tostring(p5) == type(p6) .. tostring(p6) then
				return 0
			end

			return 1
		end or data.compareKeys
	)

	if not (#sorted > 0) then
		return v2
	end

	local v3 = v2 .. data.spacingOuter

	local v4 = p2 .. data.indent

	for i = 1, #sorted do
		local v5 = sorted[i]
		local v6 = p[v5]

		v3 = (v3 .. v4) .. callback(v5, data, v4, p3, p4) .. v .. callback(v6, data, v4, p3, p4)

		if i < #sorted then
			v3 ..= (",%s"):format((tostring(data.spacingInner)))
		elseif not data.min then
			v3 ..= ","
		end
	end

	return v3 .. data.spacingOuter .. p2
end

function Collections.printMapEntries(p, data, p2: string, p3: number, p4, callback, value: string?)
	local v = value or " => "
	local v2 = ""

	local sorted = array.sort(
		object.keys(p),
		(data.compareKeys == nil or data.compareKeys == object.None) and function(p5, p6): number
			if type(p5) .. tostring(p5) < type(p6) .. tostring(p6) then
				return -1
			end

			if type(p5) .. tostring(p5) == type(p6) .. tostring(p6) then
				return 0
			end

			return 1
		end or data.compareKeys
	)

	if not (#sorted > 0) then
		return v2
	end

	local v3 = v2 .. data.spacingOuter

	local v4 = p2 .. data.indent

	for i = 1, #sorted do
		local v5 = sorted[i]
		local v6 = p[v5]

		local v7 = v3 .. v4

		if i == data.maxWidth + 1 then
			v3 = v7 .. "…"
			break
		end

		v3 = v7 .. callback(v5, data, v4, p3, p4) .. v .. callback(v6, data, v4, p3, p4)

		if i < #sorted then
			v3 ..= (",%s"):format((tostring(data.spacingInner)))
		elseif not data.min then
			v3 ..= ","
		end
	end

	return v3 .. data.spacingOuter .. p2
end

function Collections.printListItems(list, data, p: string, p2: number, p3, callback)
	local v = ""

	if not (#list > 0) then
		return v
	end

	local v2 = v .. data.spacingOuter

	local v3 = p .. data.indent

	for i = 1, #list do
		v2 ..= v3

		if i == data.maxWidth + 1 then
			v2 ..= "…"
			break
		end

		if list[i] ~= nil then
			v2 ..= callback(list[i], data, v3, p2, p3)
		end

		if i < #list then
			v2 ..= (",%s"):format((tostring(data.spacingInner)))
		elseif not data.min then
			v2 ..= ","
		end
	end

	return v2 .. data.spacingOuter .. p
end

return Collections