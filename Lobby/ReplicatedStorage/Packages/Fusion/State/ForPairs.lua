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

local function forPairsCleanup(p, p2, p3)
	cleanup(p)
	cleanup(p2)

	if p3 then
		cleanup(p3)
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
	local keyIOMap = self._keyIOMap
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

	local outputTable = self._outputTable
	local oldOutputTable = self._oldOutputTable
	self._oldOutputTable = outputTable
	self._outputTable = oldOutputTable

	local _oldOutputTable = self._oldOutputTable
	local _outputTable = self._outputTable
	table.clear(_outputTable)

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

		local v7 = oldInputTable[k] ~= v5

		if not v7 then
			for k2, dependencyValue in pairs(v6.dependencyValues) do
				if dependencyValue ~= k2:get(false) then
					v7 = true
					break
				end
			end
		end

		if v7 then
			local dependencySet2 = v6.dependencySet
			local oldDependencySet2 = v6.oldDependencySet
			v6.oldDependencySet = dependencySet2
			v6.dependencySet = oldDependencySet2
			table.clear(v6.dependencySet)

			local v8, v9, v10, v11 = captureDependencies(v6.dependencySet, self._processor, k, v5)

			if v8 then
				local v12 = _oldOutputTable[v9]

				if v12 ~= v10 then
					v4 = true

					if v12 ~= nil then
						local v13 = meta[v9]

						local success, result = xpcall(self._destructor, parseError, v9, v12, v13)

						if not success then
							logErrorNonFatal("forPairsDestructorError", result)
						end
					end
				end

				if _outputTable[v9] ~= nil then
					local v13 = nil
					local v14 = nil

					for k2, v15 in pairs(keyIOMap) do
						if v15 ~= v9 then
							continue
						end

						v14 = inputTable[k2]

						if v14 ~= nil then
							v13 = k2
							break
						end
					end

					if v13 ~= nil then
						logError(
							"forPairsKeyCollision",
							nil,
							tostring(v9),
							tostring(v13),
							tostring(v14),
							tostring(k),
							(tostring(v5))
						)
					end
				end

				oldInputTable[k] = v5

				keyIOMap[k] = v9

				meta[v9] = v11

				_oldOutputTable[v9] = v10

				_outputTable[v9] = v10
			else
				local dependencySet3 = v6.dependencySet
				local oldDependencySet3 = v6.oldDependencySet
				v6.oldDependencySet = dependencySet3
				v6.dependencySet = oldDependencySet3

				logErrorNonFatal("forPairsProcessorError", v9)
			end
		else
			local v8 = keyIOMap[k]

			if _outputTable[v8] ~= nil then
				local v9 = nil
				local v10 = nil

				for k2, v11 in pairs(keyIOMap) do
					if v8 ~= v11 then
						continue
					end

					v10 = inputTable[k2]

					if v10 ~= nil then
						v9 = k2
						break
					end
				end

				if v9 ~= nil then
					logError(
						"forPairsKeyCollision",
						nil,
						tostring(v8),
						tostring(v9),
						tostring(v10),
						tostring(k),
						(tostring(v5))
					)
				end
			end

			_outputTable[v8] = _oldOutputTable[v8]
		end
	end

	for k in pairs(_oldOutputTable) do
		if _outputTable[k] ~= nil then
			continue
		end

		local v5 = _oldOutputTable[k]
		local v6 = meta[k]

		if v5 ~= nil then
			local success, result = xpcall(self._destructor, parseError, k, v5, v6)

			if not success then
				logErrorNonFatal("forPairsDestructorError", result)
			end
		end

		meta[k] = nil

		self._keyData[k] = nil
		v4 = true
	end

	for k in pairs(oldInputTable) do
		if inputTable[k] ~= nil then
			continue
		end

		oldInputTable[k] = nil

		keyIOMap[k] = nil
	end

	return v4
end

local function ForPairs(inputTable, processor, destructor)
	if destructor == nil then
		destructor = forPairsCleanup
	end

	local inputIsState

	if inputTable.type == "State" then
		inputIsState = typeof(inputTable.get) == "function"
	else
		inputIsState = false
	end

	local object = setmetatable({
		type = "State",
		kind = "ForPairs",
		dependencySet = {},
		dependentSet = setmetatable({}, v3),
		_oldDependencySet = {},
		_processor = processor,
		_destructor = destructor,
		_inputIsState = inputIsState,
		_inputTable = inputTable,
		_oldInputTable = {},
		_outputTable = {},
		_oldOutputTable = {},
		_keyIOMap = {},
		_keyData = {},
		_meta = {}
	}, v2)

	initDependency(object)
	object:update()

	return object
end

return ForPairs