local parent = script.Parent.Parent
require(parent.Types)
local captureDependencies = require(parent.Dependencies.captureDependencies)
local initDependency = require(parent.Dependencies.initDependency)
local useDependency = require(parent.Dependencies.useDependency)
local logErrorNonFatal = require(parent.Logging.logErrorNonFatal)
local isSimilar = require(parent.Utility.isSimilar)

local v = {}

local v2 = { __index = v }
local v3 = { __mode = "k" }

function v:get(flag: boolean?)
	if flag ~= false then
		useDependency(self)
	end

	return self._value
end

function v:update(): boolean
	for k in pairs(self.dependencySet) do
		k.dependentSet[self] = nil
	end

	local dependencySet = self.dependencySet
	local oldDependencySet = self._oldDependencySet
	self._oldDependencySet = dependencySet
	self.dependencySet = oldDependencySet
	table.clear(self.dependencySet)

	local v4, v5 = captureDependencies(self.dependencySet, self._callback)

	if v4 then
		local value = self._value
		self._value = v5

		for k in pairs(self.dependencySet) do
			k.dependentSet[self] = true
		end

		return not isSimilar(value, v5)
	else
		logErrorNonFatal("computedCallbackError", v5)

		local dependencySet2 = self.dependencySet
		local _oldDependencySet = self._oldDependencySet
		self._oldDependencySet = dependencySet2
		self.dependencySet = _oldDependencySet

		for k in pairs(self.dependencySet) do
			k.dependentSet[self] = true
		end

		return false
	end
end

local function Computed(callback)
	local self = setmetatable({
		type = "State",
		kind = "Computed",
		dependencySet = {},
		dependentSet = setmetatable({}, v3),
		_oldDependencySet = {},
		_callback = callback,
		_value = nil
	}, v2)

	initDependency(self)
	self:update()

	return self
end

return Computed