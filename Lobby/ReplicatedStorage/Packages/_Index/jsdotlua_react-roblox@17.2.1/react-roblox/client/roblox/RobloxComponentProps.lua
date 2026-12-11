local __DEV__ = _G.__DEV__
local CollectionService = game:GetService("CollectionService")
local luaupolyfill = require(script.Parent.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local object = luaupolyfill.Object
local inspect = luaupolyfill.util.inspect

local Shared = require(script.Parent.Parent.Parent.Parent:WaitForChild("shared"))
local console = Shared.console

local react = require(script.Parent.Parent.Parent.Parent:WaitForChild("react"))
local Shared2 = require(script.Parent.Parent.Parent.Parent:WaitForChild("shared"))
local reactSymbols = Shared2.ReactSymbols
local SingleEventManager = require(script.Parent:WaitForChild("SingleEventManager"))

local Shared3 = require(script.Parent.Parent.Parent.Parent:WaitForChild("shared"))
local kind = Shared3.Type
local getDefaultInstanceProperty = require(script.Parent:WaitForChild("getDefaultInstanceProperty"))
require(script.Parent.Parent:WaitForChild("ReactRobloxHostTypes.roblox"))

local react2 = require(script.Parent.Parent.Parent.Parent:WaitForChild("react"))
local tag = react2.Tag

local instanceToEventManager = {}
local instanceToBindings = {}

local function identity(...)
	return ...
end

local function setRobloxInstanceProperty(instance, p, p2)
	if p2 == nil then
		local success, _ = pcall(instance.ResetPropertyToDefault, instance, p)

		if success then
			return
		end

		local v
		v, p2 = getDefaultInstanceProperty(instance.ClassName, p)
	end

	instance[p] = p2
end

local function removeBinding(instance, p) -- 1 equivalent call inferred from this helper
	local v = instanceToBindings[instance]

	if v ~= nil then
		local v2 = v[p]

		if v2 then
			v2()
		end

		v[p] = nil
	end
end

local function attachBinding(instance, p, object2)
	local function updateBoundProperty(p2)
		local success, result = xpcall(setRobloxInstanceProperty, identity, instance, p, p2)

		if not success then
			local source = object2._source or "<enable DEV mode for stack>"
			local v = string.format(
				"Error updating binding or ref assigned to key %s of '%s' (%s).\n\nUpdated value:\n  %s\n\nError:\n  %s\n\n%s\n",
				p,
				instance.Name,
				instance.ClassName,
				tostring(p2),
				result,
				source
			)

			console.error(v)

			error(v, 0)
		end
	end

	if instanceToBindings[instance] == nil then
		instanceToBindings[instance] = {}
	end

	instanceToBindings[instance][p] = react.__subscribeToBinding(object2, updateBoundProperty)

	updateBoundProperty(object2:getValue())
end

local function applyTags(instance, value: string?, value2: string?)
	if __DEV__ and value2 ~= nil and typeof(value2) ~= "string" then
		console.error(
			"Type provided for ReactRoblox.Tag is invalid - tags should be specified as a single string, with individual tags delimited by spaces. Instead received:\n%s",
			inspect(value2)
		)

		return
	end

	local set = {}

	for k in string.gmatch(value or "", "%S+") do
		set[k] = true
	end

	local set2 = {}

	for k in string.gmatch(value2 or "", "%S+") do
		set2[k] = true
	end

	for tag2, _ in set do
		if not set2[tag2] then
			CollectionService:RemoveTag(instance, tag2)
		end
	end

	for tag2, _ in set2 do
		if not set[tag2] then
			CollectionService:AddTag(instance, tag2)
		end
	end
end

local function removeAllTags(folder) -- 2 equivalent calls inferred from this helper
	for _, tag2 in CollectionService:GetTags(folder) do
		CollectionService:RemoveTag(folder, tag2)
	end
end

local function applyProp(instance, p, item, p2)
	local v = kind.of(p)

	if v == kind.HostEvent or v == kind.HostChangeEvent then
		local v2 = instanceToEventManager[instance]

		if v2 == nil then
			v2 = SingleEventManager.new(instance)
			instanceToEventManager[instance] = v2
		end

		local name = p.name

		if v == kind.HostChangeEvent then
			v2:connectPropertyChange(name, item)
		else
			v2:connectEvent(name, item)
		end
	else
		local v2

		if typeof(item) == "table" then
			v2 = item["$$typeof"] == reactSymbols.REACT_BINDING_TYPE
		else
			v2 = false
		end

		local v3

		if p2 == nil or typeof(p2) ~= "table" then
			v3 = false
		else
			v3 = p2["$$typeof"] == reactSymbols.REACT_BINDING_TYPE
		end

		if v3 then
			removeBinding(instance, p) -- inferred equivalent call
		end

		if v2 then
			attachBinding(instance, p, item)
			return
		end

		if p == tag then
			applyTags(instance, p2, item)
			return
		end

		if item == nil then
			local success, _ = pcall(instance.ResetPropertyToDefault, instance, p)

			if success then
				return
			end

			local v4
			v4, item = getDefaultInstanceProperty(instance.ClassName, p)
		end

		instance[p] = item
	end
end

local function applyProps(p, items)
	for k, item in items do
		if k ~= "ref" and k ~= "children" then
			applyProp(p, k, item)
		end
	end
end

local function safelyApplyProperties(p, list, p2)
	for i = 1, #list, 2 do
		local item = list[i]
		local item2 = list[i + 1]

		if item2 == object.None then
			item2 = nil
		end

		if item ~= "ref" and item ~= "children" then
			applyProp(p, item, item2, p2[item])
		end
	end
end

local function cleanupBindings(p) -- 2 equivalent calls inferred from this helper
	local v = instanceToBindings[p]

	if v ~= nil then
		for _, v2 in v do
			v2()
		end

		instanceToBindings[p] = nil
	end
end

local RobloxComponentProps = {}

function RobloxComponentProps.setInitialProperties(instance, _: string, p, _)
	local success, result = xpcall(applyProps, identity, instance, p)

	if not success then
		local v = string.format(
			"Error applying initial props to Roblox Instance '%s' (%s):\n  %s\n",
			instance.Name,
			instance.ClassName,
			result
		)

		console.error(v)

		error(v, 0)
	end

	if instanceToEventManager[instance] ~= nil then
		instanceToEventManager[instance]:resume()
	end
end

function RobloxComponentProps.updateProperties(instance, p, p2)
	if instanceToEventManager[instance] ~= nil then
		instanceToEventManager[instance]:suspend()
	end

	local success, result = xpcall(safelyApplyProperties, identity, instance, p, p2)

	if not success then
		local v = string.format(
			"Error updating props on Roblox Instance '%s' (%s):\n  %s\n",
			instance.Name,
			instance.ClassName,
			result
		)

		console.error(v)

		error(v, 0)
	end

	if instanceToEventManager[instance] ~= nil then
		instanceToEventManager[instance]:resume()
	end
end

function RobloxComponentProps.cleanupHostComponent(folder)
	if instanceToEventManager[folder] ~= nil then
		instanceToEventManager[folder] = nil
	end

	cleanupBindings(folder) -- inferred equivalent call

	if typeof(folder) ~= "Instance" then
		return
	end

	removeAllTags(folder) -- inferred equivalent call

	for _, descendant in folder:GetDescendants() do
		if instanceToEventManager[descendant] ~= nil then
			instanceToEventManager[descendant] = nil
		end

		cleanupBindings(descendant) -- inferred equivalent call
		removeAllTags(folder) -- inferred equivalent call
	end
end

RobloxComponentProps._instanceToEventManager = instanceToEventManager
RobloxComponentProps._instanceToBindings = instanceToBindings
return RobloxComponentProps