local jestgettype = require(script.Parent.Parent.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType

local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local object = luaupolyfill.Object
local array = luaupolyfill.Array
local instanceof = luaupolyfill.instanceof

local jestrobloxshared = require(script.Parent.Parent.Parent:WaitForChild("jest-roblox-shared"))
local robloxInstance = jestrobloxshared.RobloxInstance
local instanceSubset = robloxInstance.InstanceSubset

local Collections = require(script.Parent.Parent:WaitForChild("Collections"))
local printTableEntries = Collections.printTableEntries

require(script.Parent.Parent:WaitForChild("Types"))

local function printInstance(instance, data, p: string, count: number, p2, callback)
	local v = ""

	local children = instance:GetChildren()
	table.sort(children, function(a, b): boolean
		return a.Name < b.Name
	end)

	local listProps = robloxInstance.listProps(instance)
	local filtered = object.keys(listProps)

	if not data.printInstanceDefaults then
		local listDefaultProps = robloxInstance.listDefaultProps(instance.ClassName)
		filtered = array.filter(filtered, function(p3): boolean
			return listProps[p3] ~= listDefaultProps[p3]
		end)
	end

	table.sort(filtered)

	local v2 = #filtered > 0
	local v3 = #children > 0

	if not (v2 or v3) then
		return v
	end

	local v4 = v .. data.spacingOuter

	local v5 = p .. data.indent

	for i, v6 in ipairs(filtered) do
		local listProp = listProps[v6]

		if listProp == object.None then
			listProp = nil
		end

		local v7 = getType(listProp) == "Instance" and 1e999 or count
		local v8 = callback(v6, data, v5, count, p2)
		local v9 = callback(listProp, data, v5, v7, p2)

		v4 = string.format("%s%s%s: %s", v4, v5, v8, v9)

		if i == #filtered and not v3 then
			if not data.min then
				v4 ..= ","
			end
		else
			v4 ..= "," .. data.spacingInner
		end
	end

	for i, child in ipairs(children) do
		local v6 = callback(child.Name, data, v5, count, p2)
		local v7 = callback(child, data, v5, count, p2)

		v4 = string.format("%s%s%s: %s", v4, v5, v6, v7)

		if i == #children then
			if not data.min then
				v4 ..= ","
			end
		else
			v4 ..= "," .. data.spacingInner
		end
	end

	return v4 .. data.spacingOuter .. p
end

local RobloxInstance = {}

function RobloxInstance.serialize(instance, p, p2: string, count: number, p3, p4)
	count += 1

	if p.maxDepth <= count then
		return string.format("\"%s\" [%s]", instance.Name, instance.ClassName)
	end

	if instanceof(instance, instanceSubset) then
		return instance.ClassName .. " {" .. printTableEntries(instance.subset, p, p2, count, p3, p4) .. "}"
	end

	return instance.ClassName .. " {" .. printInstance(instance, p, p2, count, p3, p4) .. "}"
end

function RobloxInstance.test(p)
	return getType(p) == "Instance" or instanceof(p, instanceSubset)
end

return RobloxInstance