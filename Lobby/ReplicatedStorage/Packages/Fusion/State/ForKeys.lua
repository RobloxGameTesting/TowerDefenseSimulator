local parent = script.Parent.Parent
require(parent.PubTypes)
require(parent.Types)
local captureDependencies = require(parent.Dependencies.captureDependencies)
local initDependency = require(parent.Dependencies.initDependency)
local useDependency = require(parent.Dependencies.useDependency)
local parseError = require(parent.Logging.parseError)
local logErrorNonFatal = require(parent.Logging.logErrorNonFatal)
local logError = require(parent.Logging.logError)
local cleanup = require(parent.Utility.cleanup)

local v = {}

local v2 = { __index = v }
local v3 = { __mode = "k" }

local function forKeysCleanup(p, p2)
	cleanup(p)

	if p2 then
		cleanup(p2)
	end
end

function v:get(flag: boolean?)
	if flag ~= false then
		useDependency(self)
	end

	return self._outputTable
end

function v:update()
	local inputIsState = self._inputIsState
	local oldInputTable = self._oldInputTable
	local inputTable = self._inputTable
	local keyOIMap = self._keyOIMap
	local outputTable = self._outputTable
	local meta = self._meta

	if inputIsState then
		inputTable = inputTable:get(false)
	end

	local v4 = false

	for k in pairs(self.dependencySet) do
		k.dependentSet[self] = nil
	end

	local dependencySet = self.dependencySet
	local oldDependencySet = self._oldDependencySet
	self._oldDependencySet = dependencySet
	self.dependencySet = oldDependencySet
	table.clear(self.dependencySet)

	if inputIsState then
		self._inputTable.dependentSet[self] = true
		self.dependencySet[self._inputTable] = true
	end

	for k, v5 in pairs(inputTable) do
		local v6 = self._keyData[k]

		if v6 == nil then
			v6 = {
				dependencySet = setmetatable({}, v3),
				oldDependencySet = setmetatable({}, v3),
				dependencyValues = setmetatable({}, v3)
			}

			self._keyData[k] = v6
		end

		local v7 = oldInputTable[k] == nil

		if not v7 then
			for k2, dependencyValue in pairs(v6.dependencyValues) do
				if dependencyValue ~= k2:get(false) then
					v7 = true
					break
				end
			end
		end

		if not v7 then
			continue
		end

		local dependencySet2 = v6.dependencySet
		local oldDependencySet2 = v6.oldDependencySet
		v6.oldDependencySet = dependencySet2
		v6.dependencySet = oldDependencySet2
		table.clear(v6.dependencySet)

		local v8, v9, v10 = captureDependencies(v6.dependencySet, self._processor, k)

		if v8 then
			local v11 = keyOIMap[v9]

			if v11 ~= k and inputTable[v11] ~= nil then
				logError("forKeysKeyCollision", nil, tostring(v9), tostring(v11), (tostring(v9)))
			end

			oldInputTable[k] = v5

			meta[v9] = v10

			keyOIMap[v9] = k

			outputTable[v9] = v5
			v4 = true
		else
			local dependencySet3 = v6.dependencySet
			local oldDependencySet3 = v6.oldDependencySet
			v6.oldDependencySet = dependencySet3
			v6.dependencySet = oldDependencySet3

			logErrorNonFatal("forKeysProcessorError", v9)
		end
	end

	for k, v5 in pairs(keyOIMap) do
		if inputTable[v5] ~= nil then
			continue
		end

		local v6 = meta[k]

		local success, result = xpcall(self._destructor, parseError, k, v6)

		if not success then
			logErrorNonFatal("forKeysDestructorError", result)
		end

		oldInputTable[v5] = nil

		meta[k] = nil

		keyOIMap[k] = nil

		outputTable[k] = nil

		self._keyData[v5] = nil
		v4 = true
	end

	return v4
end

local function ForKeys(inputTable, processor, destructor)
	if destructor == nil then
		destructor = forKeysCleanup
	end

	local inputIsState

	if inputTable.type == "State" then
		inputIsState = typeof(inputTable.get) == "function"
	else
		inputIsState = false
	end

	local object = setmetatable({
		type = "State",
		kind = "ForKeys",
		dependencySet = {},
		dependentSet = setmetatable({}, v3),
		_oldDependencySet = {},
		_processor = processor,
		_destructor = destructor,
		_inputIsState = inputIsState,
		_inputTable = inputTable,
		_oldInputTable = {},
		_outputTable = {},
		_keyOIMap = {},
		_keyData = {},
		_meta = {}
	}, v2)

	initDependency(object)
	object:update()

	return object
end

return ForKeys