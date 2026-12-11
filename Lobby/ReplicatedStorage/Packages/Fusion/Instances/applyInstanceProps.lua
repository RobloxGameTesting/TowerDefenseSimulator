local parent = script.Parent.Parent
require(parent.PubTypes)
local onDestroy = require(parent.Instances.onDestroy)
local cleanup = require(parent.Utility.cleanup)
local xtypeof = require(parent.Utility.xtypeof)
local logError = require(parent.Logging.logError)
local logWarn = require(parent.Logging.logWarn)
local Observer = require(parent.State.Observer)

local function setProperty_unsafe(p, p2: string, p3)
	p[p2] = p3
end

local function testPropertyAssignable(p, p2: string)
	p[p2] = p[p2]
end

local function setProperty(instance, p: string, p2)
	if not pcall(setProperty_unsafe, instance, p, p2) then
		if not pcall(testPropertyAssignable, instance, p) then
			logError("cannotAssignProperty", nil, instance.ClassName, p)
			return
		end

		local typeName = typeof(p2)
		local typeName2 = typeof(instance[p])
		logError("invalidPropertyType", nil, instance.ClassName, p, typeName2, typeName)
	end
end

local function bindProperty(p, p2: string, object, list)
	if xtypeof(object) ~= "State" then
		setProperty(p.instance, p2, object)

		return
	end

	local v = false
	local function updateLater()
		if not v then
			v = true
			task.defer(function()
				v = false
				setProperty(p.instance, p2, object:get(false))
			end)
		end
	end

	setProperty(p.instance, p2, object:get(false))
	table.insert(list, Observer(object):onChange(updateLater))
end

local function applyInstanceProps(p, p2)
	if p2.instance == nil then
		return logWarn("applyPropsNilRef")
	end

	local v = { self = {}, descendants = {}, ancestor = {}, observer = {} }

	local v2 = {}

	for k, v3 in pairs(p) do
		local v4 = xtypeof(k)

		if v4 == "string" then
			if k ~= "Parent" then
				bindProperty(p2, k, v3, v2)
			end
		elseif v4 == "SpecialKey" then
			local stage = k.stage
			local v5 = v[stage]

			if v5 == nil then
				logError("unrecognisedPropertyStage", nil, stage)
			else
				v5[k] = v3
			end
		else
			logError("unrecognisedPropertyKey", nil, xtypeof(k))
		end
	end

	for k, v3 in pairs(v.self) do
		k:apply(v3, p2, v2)
	end

	for k, descendant in pairs(v.descendants) do
		k:apply(descendant, p2, v2)
	end

	if p.Parent ~= nil then
		bindProperty(p2, "Parent", p.Parent, v2)
	end

	for k, v3 in pairs(v.ancestor) do
		k:apply(v3, p2, v2)
	end

	for k, v3 in pairs(v.observer) do
		k:apply(v3, p2, v2)
	end

	onDestroy(p2, cleanup, v2)
end

return applyInstanceProps