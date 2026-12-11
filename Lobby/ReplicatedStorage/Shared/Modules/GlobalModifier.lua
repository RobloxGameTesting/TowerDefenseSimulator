local GlobalModifier = {}
GlobalModifier.__index = GlobalModifier

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
require(ReplicatedStorage.Shared.Types.PromiseTypes)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local isServer = RunService:IsServer()
local v = {}

local function addModifierTimer(state) -- 1 equivalent call inferred from this helper
	local v2 = next(v) == nil

	v[state] = true

	if not v2 then
		return
	end

	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
		local v3 = dt * GameState.TimeScale

		for k in v do
			if k.Enabled and k._timeLeft then
				k._timeLeft -= v3

				if k._timeLeft <= 0 then
					k:setEnabled(false)
					v[k] = nil

					k._timeLeft = nil
					k.TimerChanged:Fire(nil)
				end
			else
				v[k] = nil
			end
		end

		if not next(v) then
			heartbeatConnection:Disconnect()
		end
	end)
end

local function api(maid, self)
	local v2 = {}

	function v2.cancel()
		task.delay(0, function()
			self:setEnabled(false)
		end)
	end

	function v2:modifyInstance(p, flag: boolean?)
		local parent2 = p.Parent
		local children = p.Children
		local events = p.Events
		local tags = p.Tags
		local attributes = p.Attributes

		local parent3 = self.Parent

		p.Parent = nil
		p.Children = nil
		p.Events = nil
		p.Tags = nil
		p.Attributes = nil

		local v3 = {}
		local parentsByChild = {}

		for k, v4 in pairs(p) do
			v3[k] = self[k]
			self[k] = v4
		end

		if children then
			for _, child in children do
				if child.Parent ~= nil then
					parentsByChild[child] = child.Parent
				end

				child.Parent = self
			end
		end

		if events then
			for k, event in events do
				v2.connect(self[k], function(...)
					event(self, ...)
				end)
			end
		end

		if tags then
			for _, tag in tags do
				self:AddTag(tag)
			end
		end

		if attributes then
			for k, attribute in attributes do
				self:SetAttribute(k, attribute)
			end
		end

		if parent2 then
			self.Parent = parent2
		end

		maid:Mark(function()
			if not flag then
				for k, v4 in v3 do
					if self[k] == p[k] then
						self[k] = v4
					end
				end
			end

			for k, parent in parentsByChild do
				k.Parent = parent
			end

			if parent3 ~= nil then
				self.Parent = parent3
			end
		end)

		return self
	end

	function v2.makeInstance(className: string, p)
		local instance = Instance.new(className)
		maid:Mark(instance)

		if p then
			v2.modifyInstance(instance, p, true)
		end

		return instance
	end

	function v2.connect(object, callback)
		local connection = object:Connect(callback)
		maid:Mark(connection)

		return connection
	end

	function v2.task(thread: thread)
		maid:Mark(thread)

		return thread
	end

	function v2.getPathNames()
		local paths = {}

		for k, path in GameState.Paths do
			paths[k] = path
		end

		return paths
	end

	function v2:promise()
		maid:Mark(function()
			self:cancel()
		end)

		return self
	end

	function v2.middleware(callback)
		maid:Mark(callback)

		return callback
	end

	function v2.setTimeLeft(p: number?)
		self:setTimeLeft(p)
	end

	return v2
end

function GlobalModifier.new(p, flag: boolean?)
	local self = setmetatable({}, GlobalModifier)

	self._timeLeft = nil
	self._data = p
	self._maid = Maid.new()
	self.Enabled = false
	self._api = api(self._maid, self)
	self.EnabledChanged = Signal.new()
	self:setEnabled(flag == nil or flag)

	return self
end

function GlobalModifier:setTimeLeft(timeLeft: number?)
	local v2 = self._timeLeft ~= nil

	self._timeLeft = timeLeft

	if not timeLeft or not v2 and timeLeft then
		self.TimerChanged:Fire(timeLeft)
	end

	if not timeLeft then
		v[self] = nil

		return
	end

	addModifierTimer(self) -- inferred equivalent call
end

function GlobalModifier:setEnabled(enabled: boolean, ...)
	if self.Enabled == enabled then
		return
	end

	self.Enabled = enabled
	local enabledArguments

	if enabled then
		enabledArguments = table.pack(...)
	end

	self._enabledArguments = enabledArguments
	self.EnabledChanged:Fire(enabled)

	if enabled then
		if isServer then
			if self._data.onEnableServer then
				self._data.onEnableServer(self._api, self._maid, self._api.cancel, ...)
			end
		elseif self._data.onEnableClient then
			self._data.onEnableClient(self._api, self._maid)
		end
	else
		if isServer then
			if self._data.onDisableServer then
				self._data.onDisableServer(...)
			end
		elseif self._data.onDisableClient then
			self._data.onDisableClient(...)
		end

		self._maid:Sweep()
	end
end

function GlobalModifier:Destroy()
	self:setEnabled(false)

	self._maid:Sweep()
end

return GlobalModifier