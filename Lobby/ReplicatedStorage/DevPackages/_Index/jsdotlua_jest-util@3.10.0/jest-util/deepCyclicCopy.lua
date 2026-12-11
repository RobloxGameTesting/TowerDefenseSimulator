local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local object = luaupolyfill.Object
local set = luaupolyfill.Set
local weakMap = luaupolyfill.WeakMap

local deepCyclicCopyObject
local deepCyclicCopyArray

local blacklist = set.new()

local function deepCyclicCopy(p, p2, object2)
	local v = p2 or { blacklist = blacklist, keepPrototype = false }
	local v2 = object2 or weakMap.new()

	if typeof(p) ~= "table" then
		return p
	end

	if v2:has(p) then
		return v2:get(p)
	end

	if array.isArray(p) then
		return (deepCyclicCopyArray(p, v, v2))
	end

	return deepCyclicCopyObject(p, v, v2)
end

deepCyclicCopyObject = function(p, p2, object2)
	local v = {}

	if p2.keepPrototype then
		warn("Prototype copying is not supported")
	end

	local reduced = array.reduce(object.keys(p), function(p3, p4)
		p3[p4] = { value = p[p4] }

		return p3
	end, {})

	object2:set(p, v)

	array.forEach(object.keys(reduced), function(p3)
		if p2.blacklist ~= nil and p2.blacklist:has(p3) then
			reduced[p3] = nil
			return
		end

		local v2 = reduced[p3]

		if typeof(v2.value) ~= "nil" then
			v2.value = deepCyclicCopy(v2.value, {
				blacklist = blacklist,
				keepPrototype = p2.keepPrototype
			}, object2)
		end

		v2.configurable = true
	end)

	return object.assign(v, array.reduce(object.keys(reduced), function(p3, p4)
		p3[p4] = reduced[p4].value
		return p3
	end, {}))
end

deepCyclicCopyArray = function(list, p, object2)
	local result = {}

	if p.keepPrototype then
		warn("Prototype copying is not supported")
	end

	local v = #list

	object2:set(list, result)

	for i = 1, v do
		result[i] = deepCyclicCopy(list[i], {
			blacklist = blacklist,
			keepPrototype = p.keepPrototype
		}, object2)
	end

	return result
end

return { default = deepCyclicCopy }