local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Modules.Thread)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local StateManager = {}
StateManager.__index = StateManager

local function invokeCallback(entity, callback, list) -- 4 equivalent calls inferred from this helper
	if entity == nil then
		return callback(table.unpack(list))
	end

	return callback(entity, table.unpack(list))
end

function StateManager.new(p)
	local object = setmetatable({}, StateManager)

	object._states = {}
	object._onLeaveArgs = {}
	local cancelThreadsOnStateChange

	if p then
		cancelThreadsOnStateChange = p.cancelThreadsOnStateChange or false
	else
		cancelThreadsOnStateChange = false
	end

	object._cancelThreadsOnStateChange = cancelThreadsOnStateChange
	object._entity = p and p.entity or nil

	object.queue = {}
	object.previousState = nil
	object.currentState = nil

	return object
end

function StateManager:update()
	if #self.queue == 0 then
		return
	end

	local v = self.queue[1]
	table.remove(self.queue, 1)
	self:changeState(v.stateName, table.unpack(v.args))

	return v
end

function StateManager:step(p: number)
	if self.currentState and self.currentState.onUpdate then
		invokeCallback(self._entity, self.currentState.onUpdate, { p }) -- inferred equivalent call
	end
end

function StateManager.getState(p)
	return if p.currentState then p.currentState.name else ""
end

function StateManager:enqueueState(stateName: string, ...)
	if self._states[stateName] then
		table.insert(self.queue, {
			stateName = stateName,
			args = { ... }
		})
	else
		warn(`{stateName} is not an existing state`)
	end
end

function StateManager:resetQueue()
	self.queue = {}
end

function StateManager:addState(p)
	self._states[p.name] = p
end

function StateManager:addStates(list)
	for _, item in ipairs(list) do
		self:addState(item)
	end
end

function StateManager:removeState(p)
	self._states[p] = nil
end

function StateManager:changeState(p, ...)
	local v = { ... }
	local state = self._states[p]
	assert(state, `{p} is not an existing state`)

	local currentState = self.currentState
	self.previousState = self.currentState
	self.currentState = state

	if currentState and currentState.onLeave then
		local v2

		if self._onLeaveArgs[currentState.name] then
			v2 = self._onLeaveArgs[currentState.name]
			self._onLeaveArgs[currentState.name] = nil
		else
			v2 = {}
		end

		invokeCallback(self._entity, currentState.onLeave, v2) -- inferred equivalent call
	end

	if state.onEnter then
		if self._cancelThreadsOnStateChange then
			if self._currentThread then
				task.cancel(self._currentThread)
				self._currentThread = nil
			end

			local v2 = false

			local thread = task.spawn(function()
				local v3 = invokeCallback(self._entity, state.onEnter, v) -- inferred equivalent call

				if v3 then
					self._onLeaveArgs[state.name] = v3
				end

				v2 = true
			end)
			self._currentThread = thread

			while not v2 do
				TimescaleUtilities.Wait(0.01)

				if self._currentThread ~= thread then
					break
				end
			end
		else
			local v2 = invokeCallback(self._entity, state.onEnter, v) -- inferred equivalent call

			if v2 then
				self._onLeaveArgs[state.name] = v2
			end
		end
	end
end

function StateManager:Destroy()
	self._states = nil
	self._entity = nil
	self.currentState = nil
	self.previousState = nil

	setmetatable(self, nil)
end

return StateManager