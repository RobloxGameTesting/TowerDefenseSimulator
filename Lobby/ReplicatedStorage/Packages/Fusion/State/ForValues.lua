local parent = script.Parent.Parent
require(parent.PubTypes)
require(parent.Types)
local captureDependencies = require(parent.Dependencies.captureDependencies)
local initDependency = require(parent.Dependencies.initDependency)
local useDependency = require(parent.Dependencies.useDependency)
local parseError = require(parent.Logging.parseError)
local logErrorNonFatal = require(parent.Logging.logErrorNonFatal)
local cleanup = require(parent.Utility.cleanup)

local v = {}

local v2 = { __index = v }
local v3 = { __mode = "k" }

local function forValuesCleanup(p, p2)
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
	local inputTable = self._inputTable
	local oldValueCache = self._oldValueCache
	local valueCache = self._valueCache
	local set = {}
	local outputTable = {}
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

	self._oldValueCache = valueCache
	self._valueCache = oldValueCache
	table.clear(oldValueCache)

	if inputIsState then
		self._inputTable.dependentSet[self] = true
		self.dependencySet[self._inputTable] = true
	end

	for k, v5 in pairs(inputTable) do
		local v6 = valueCache[v5]
		local v7 = oldValueCache[v5]
		local v8 = v6 == nil
		local v9 = self._valueData[v5]

		if v9 == nil then
			v9 = {
				dependencySet = setmetatable({}, v3),
				oldDependencySet = setmetatable({}, v3),
				dependencyValues = setmetatable({}, v3)
			}

			self._valueData[v5] = v9
		end

		if v7 == nil or type(v7) == "table" then
			if not v8 and set[v5] == nil then
				for k2, dependencyValue in pairs(v9.dependencyValues) do
					if dependencyValue ~= k2:get(false) then
						v8 = true
						break
					end
				end

				if v8 then
					local v10 = type(v6) ~= "table" and { v6 } or v6

					for _, v11 in ipairs(v10) do
						local v12 = meta[v11]
						local success, result = xpcall(self._destructor, parseError, v11, v12)

						if not success then
							logErrorNonFatal("forValuesDestructorError", result)
						end

						meta[v11] = nil
					end

					local dependencySet2 = v9.dependencySet
					local oldDependencySet2 = v9.oldDependencySet
					v9.oldDependencySet = dependencySet2
					v9.dependencySet = oldDependencySet2

					table.clear(v9.dependencySet)

					valueCache[v5] = nil
					v6 = nil
				else
					set[v5] = true
				end
			end
		else
			v6 = v7
			v8 = false
		end

		local v10

		if v8 or type(v6) ~= "table" then
			v10 = v6
		else
			local count = #v6

			if count > 0 then
				v10 = v6[count]
				table.remove(v6, count)
			else
				v8 = true
			end
		end

		if v8 then
			local success, result, v11

			if set[v5] then
				success, result, v11 = pcall(self._processor, v5)
			else
				success, result, v11 = captureDependencies(v9.dependencySet, self._processor, v5)
			end

			if success then
				meta[result] = v11

				set[v5] = true
				v10 = result
				v4 = true
			else
				logErrorNonFatal("forValuesProcessorError", result)
			end
		end

		if v10 == nil then
			continue
		end

		if type(v10) == "userdata" or type(v10) == "table" then
			local v11 = oldValueCache[v5]

			if not v11 then
				v11 = {}
				oldValueCache[v5] = v11
			end

			table.insert(v11, v10)
		else
			oldValueCache[v5] = v10
		end

		outputTable[k] = v10
	end

	for k, v5 in pairs(valueCache) do
		if type(v5) == "table" then
			for _, v6 in ipairs(v5) do
				local v7 = meta[v6]
				local success, result = xpcall(self._destructor, parseError, v6, v7)

				if not success then
					logErrorNonFatal("forValuesDestructorError", result)
				end

				meta[v6] = nil
				v4 = true
			end
		elseif oldValueCache[k] ~= v5 then
			local v6 = meta[v5]
			local success, result = xpcall(self._destructor, parseError, v5, v6)

			if not success then
				logErrorNonFatal("forValuesDestructorError", result)
			end

			meta[v5] = nil
			v4 = true
		end
	end

	self._outputTable = outputTable

	return v4
end

local function ForValues(inputTable, processor, destructor)
	if destructor == nil then
		destructor = forValuesCleanup
	end

	local inputIsState

	if inputTable.type == "State" then
		inputIsState = typeof(inputTable.get) == "function"
	else
		inputIsState = false
	end

	local object = setmetatable({
		type = "State",
		kind = "ForValues",
		dependencySet = {},
		dependentSet = setmetatable({}, v3),
		_oldDependencySet = {},
		_processor = processor,
		_destructor = destructor,
		_inputIsState = inputIsState,
		_inputTable = inputTable,
		_outputTable = {},
		_valueCache = {},
		_oldValueCache = {},
		_valueData = {},
		_meta = {}
	}, v2)

	initDependency(object)
	object:update()

	return object
end

return ForValues