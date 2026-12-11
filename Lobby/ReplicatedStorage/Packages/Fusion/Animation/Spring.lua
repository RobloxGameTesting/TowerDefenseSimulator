local parent = script.Parent.Parent
require(parent.PubTypes)
require(parent.Types)
local logError = require(parent.Logging.logError)
local logErrorNonFatal = require(parent.Logging.logErrorNonFatal)
local unpackType = require(parent.Animation.unpackType)
local SpringScheduler = require(parent.Animation.SpringScheduler)
local useDependency = require(parent.Dependencies.useDependency)
local initDependency = require(parent.Dependencies.initDependency)
local updateAll = require(parent.Dependencies.updateAll)
local xtypeof = require(parent.Utility.xtypeof)
local unwrap = require(parent.State.unwrap)

local v = {}

local v2 = { __index = v }
local v3 = { __mode = "k" }

function v:get(flag: boolean?)
	if flag ~= false then
		useDependency(self)
	end

	return self._currentValue
end

function v:setPosition(currentValue)
	local typeName = typeof(currentValue)

	if typeName ~= self._currentType then
		logError("springTypeMismatch", nil, typeName, self._currentType)
	end

	self._springPositions = unpackType(currentValue, typeName)
	self._currentValue = currentValue
	SpringScheduler.add(self)
	updateAll(self)
end

function v:setVelocity(p)
	local typeName = typeof(p)

	if typeName ~= self._currentType then
		logError("springTypeMismatch", nil, typeName, self._currentType)
	end

	self._springVelocities = unpackType(p, typeName)
	SpringScheduler.add(self)
end

function v:addVelocity(p)
	local typeName = typeof(p)

	if typeName ~= self._currentType then
		logError("springTypeMismatch", nil, typeName, self._currentType)
	end

	local v4 = unpackType(p, typeName)

	for i, v5 in ipairs(v4) do
		self._springVelocities[i] += v5
	end

	SpringScheduler.add(self)
end

function v:update(): boolean
	local goalValue = self._goalState:get(false)

	if goalValue == self._goalValue then
		local currentDamping = unwrap(self._damping)

		if typeof(currentDamping) == "number" then
			if currentDamping < 0 then
				logErrorNonFatal("invalidSpringDamping", nil, currentDamping)
			else
				self._currentDamping = currentDamping
			end
		else
			logErrorNonFatal("mistypedSpringDamping", nil, (typeof(currentDamping)))
		end

		local currentSpeed = unwrap(self._speed)

		if typeof(currentSpeed) == "number" then
			if currentSpeed < 0 then
				logErrorNonFatal("invalidSpringSpeed", nil, currentSpeed)
			else
				self._currentSpeed = currentSpeed
			end
		else
			logErrorNonFatal("mistypedSpringSpeed", nil, (typeof(currentSpeed)))
		end

		return false
	else
		self._goalValue = goalValue

		local currentType = self._currentType
		local typeName = typeof(goalValue)
		self._currentType = typeName

		local springGoals = unpackType(goalValue, typeName)
		local count = #springGoals
		self._springGoals = springGoals

		if typeName == currentType then
			if count == 0 then
				self._currentValue = self._goalValue
				return true
			end

			SpringScheduler.add(self)
			return false
		else
			self._currentValue = self._goalValue

			local springPositions = table.create(count, 0)
			local springVelocities = table.create(count, 0)

			for i, v4 in ipairs(springGoals) do
				springPositions[i] = v4
			end

			self._springPositions = springPositions
			self._springVelocities = springVelocities

			SpringScheduler.remove(self)
			return true
		end
	end
end

local function Spring(goalState, p, p2)
	local speed = p == nil and 10 or p

	local damping = p2 == nil and 1 or p2

	local dependencySet = { [goalState] = true }

	if xtypeof(speed) == "State" then
		dependencySet[speed] = true
	end

	if xtypeof(damping) == "State" then
		dependencySet[damping] = true
	end

	local object = setmetatable({
		type = "State",
		kind = "Spring",
		dependencySet = dependencySet,
		dependentSet = setmetatable({}, v3),
		_speed = speed,
		_damping = damping,
		_goalState = goalState,
		_goalValue = nil,
		_currentType = nil,
		_currentValue = nil,
		_currentSpeed = unwrap(speed),
		_currentDamping = unwrap(damping),
		_springPositions = nil,
		_springGoals = nil,
		_springVelocities = nil
	}, v2)

	initDependency(object)

	goalState.dependentSet[object] = true
	object:update()

	return object
end

return Spring