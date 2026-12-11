local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Sift = require(ReplicatedStorage.Packages.Sift)

local activeCooldowns = {}
local count = 0
local Heartbeat = RunService.Heartbeat
local connection = nil

local Cooldown = {}
Cooldown.__index = Cooldown

Cooldown.ActiveCooldowns = activeCooldowns
Cooldown.Count = count

local function startStepping()
	connection = Heartbeat:Connect(function(p)
		local v = p * GameState.TimeScale

		for k, _ in pairs(activeCooldowns) do
			local v2 = if k.TimeScaled then v else p
			k:step(v2)
		end
	end)
end

local function stopStepping() -- 1 equivalent call inferred from this helper
	connection:Disconnect()
	connection = nil
end

function Cooldown.new(value: number?, onFinish)
	local self = setmetatable({}, Cooldown)

	self.TimeScaled = true
	self.time = value or 0
	self._timeToAdd = 0
	self._forcedTime = nil
	self._active = false
	self._onFinish = onFinish

	if value then
		self:_activate()
	end

	return self
end

function Cooldown:_activate()
	activeCooldowns[self] = true
	count = Sift.Dictionary.count(activeCooldowns)
	Cooldown.Count = count
	self._active = true

	if count > 0 and connection == nil then
		connection = Heartbeat:Connect(function(p)
			local v = p * GameState.TimeScale

			for k, _ in pairs(activeCooldowns) do
				local v2 = if k.TimeScaled then v else p
				k:step(v2)
			end
		end)
	end
end

function Cooldown:deactivate()
	activeCooldowns[self] = nil
	count = Sift.Dictionary.count(activeCooldowns)
	Cooldown.Count = count
	self._active = false

	if count <= 0 and connection then
		stopStepping() -- inferred equivalent call
	end
end

function Cooldown:setTime(forcedTime: number)
	self._forcedTime = forcedTime

	if not self._active then
		self:_activate()
	end
end

function Cooldown:addTime(p: number)
	self._timeToAdd += p

	if not self._active then
		self:_activate()
	end
end

function Cooldown.getTimeLeft(p)
	return p.time
end

function Cooldown:isActive()
	return self._active
end

function Cooldown:step(p: number)
	if self._timeToAdd > 0 then
		self.time += self._timeToAdd
		self._timeToAdd = 0
	end

	if self._forcedTime then
		self.time = self._forcedTime
		self._forcedTime = nil
	end

	self.time -= p

	if self.time <= 0 then
		if self._onFinish then
			self._onFinish()
		end

		self:deactivate()
	end
end

function Cooldown:Destroy()
	self:deactivate()
end

return Cooldown