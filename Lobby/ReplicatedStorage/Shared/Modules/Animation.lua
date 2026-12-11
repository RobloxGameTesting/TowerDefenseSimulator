local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)

local localPlayer = RunService:IsClient() and Players.LocalPlayer
local isClient = RunService:IsClient()

local Animation = {}
Animation.__index = Animation

local v = {}

local function sampleField(object)
	if not (isClient and TimeField.hasFields() and object:IsTimeScaled()) then
		return nil
	end

	local fieldModel = object._fieldModel

	if not fieldModel then
		local target = object.Target

		if typeof(target) == "Instance" then
			if target:IsA("Model") then
				fieldModel = target
			else
				fieldModel = target:FindFirstAncestorOfClass("Model")
			end

			object._fieldModel = fieldModel
		end
	end

	local scaleFor = TimeField.scaleFor(fieldModel)
	return if scaleFor ~= 1 then scaleFor else nil
end

local function setSpeed(p, object, p2: number) -- 5 equivalent calls inferred from this helper
	local fieldScale = p._fieldScale

	if fieldScale then
		p2 *= fieldScale
	end

	object:AdjustSpeed(p2)
end

local function refreshField(instance, state)
	local fieldScale2 = sampleField(state)
	local fieldScale = state._fieldScale

	if fieldScale2 == fieldScale then
		return
	end

	state._fieldScale = fieldScale2

	local timeScale = GameState.TimeScale or 1
	local v2 = instance.Speed / (fieldScale or 1)
	local v3 = state.Speed * timeScale

	if math.abs(v2 - v3) > 0.0001 then
		local speed = instance:GetAttribute("Speed")

		if type(speed) == "number" then
			v3 = speed * timeScale
		else
			v3 = nil
		end

		if v3 == nil or math.abs(v2 - v3) > 0.0001 then
			return
		end
	end

	if fieldScale2 then
		v3 *= fieldScale2
	end

	instance:AdjustSpeed(v3)
end

function Animation.new(data)
	local track = data.Id and Create("Animation", {
			AnimationId = string.format("rbxassetid://%d", data.Id)
		})
		or data.Track

	local shouldStopAtEnd = data.Track and data.Track.Name == "Death" and true or data.ShouldStopAtEnd or false

	local object = setmetatable({
		Track = track,
		Speed = data.Speed or 1,
		Length = nil,
		Properties = data.Properties or {},
		Target = data.Target or localPlayer,
		IsPersistent = data.IsPersistent or false,
		IgnorePriority = data.IgnorePriority or false,
		ShouldStopAtEnd = shouldStopAtEnd,
		Entity = data.Entity
	}, Animation)

	if not data.Preload then
		return object
	end

	local success, result = pcall(function()
		return object.Target:LoadAnimation(track)
	end)

	if success and result then
		object.Controller = result
		object.Controller:SetAttribute("Speed", object.Speed)

		if data.Callback then
			object.Controller.Ended:Connect(data.Callback)
		end

		object.Controller:GetPropertyChangedSignal("IsPlaying"):Connect(function()
			if not object.Controller.IsPlaying then
				v[object.Controller] = nil

				return
			end

			object._fieldScale = sampleField(object)

			setSpeed(object, object.Controller, (object:IsTimeScaled() and GameState.TimeScale or 1) * object.Speed) -- inferred equivalent call

			v[object.Controller] = object
		end)
	end

	return object
end

function Animation:IsTimeScaled()
	return self.Entity and self.Entity.TimeScaled ~= false
end

function Animation:Load()
	if not self.Controller then
		self.Controller = self.Target:LoadAnimation(self.Track)
		self.Controller:SetAttribute("Speed", self.Speed)
		local timePosition = self.Track:GetAttribute("TimePosition")

		if timePosition then
			self.Controller.TimePosition = timePosition
		end

		self.Length = self.Controller.Length

		self.Controller:GetPropertyChangedSignal("IsPlaying"):Connect(function()
			if self.Controller.IsPlaying then
				self._fieldScale = sampleField(self)

				setSpeed(self, self.Controller, (self:IsTimeScaled() and GameState.TimeScale or 1) * self.Speed) -- inferred equivalent call

				v[self.Controller] = self
			else
				v[self.Controller] = nil

				if self._destroyConn then
					self._destroyConn:Disconnect()
					self._destroyConn = nil
				end
			end
		end)
	end
end

local v2 = {}

function Animation:Play(...)
	self:Load()

	if not self.Controller then
		return
	end

	if not self.IgnorePriority and v2[self.Target] then
		v2[self.Target]:Stop()
		v2[self.Target] = nil
	end

	if not (self.IgnorePriority or self._stoppedHooked) then
		self._stoppedHooked = true
		self.Controller.Stopped:Connect(function()
			v2[self.Target] = nil
		end)
	end

	if not self._destroyConn then
		self._destroyConn = self.Target.Destroying:Connect(function()
			v[self.Controller] = nil

			if v2[self.Target] == self.Controller then
				v2[self.Target] = nil
			end
		end)
	end

	local v3 = { ... }

	if type(v3[1]) == "function" then
		v3[1](self.Controller)
		table.remove(v3, 1)
	end

	if type(v3[1]) == "number" then
		v3[1] *= self:IsTimeScaled() and GameState.TimeScale or 1
	end

	self.Controller:Play(unpack(v3))

	if self.ShouldStopAtEnd then
		self.Controller.Stopped:Connect(function()
			self.Controller:Play(0)

			setSpeed(self, self.Controller, (self:IsTimeScaled() and GameState.TimeScale or 1) * self.Speed) -- inferred equivalent call

			self.Controller.TimePosition = self.Controller.Length
		end)
	end

	if not self.IgnorePriority then
		if self.IsPersistent == false then
			v2[self.Target] = self.Controller
			self.Controller.Priority = Enum.AnimationPriority.Action
		else
			self.Controller.Priority = Enum.AnimationPriority.Core
		end
	end

	return coroutine.resume(coroutine.create(function()
		for k, property in pairs(self.Properties) do
			self.Controller[k] = property
		end
	end)) and self.Controller
end

function Animation:Stop(p: number)
	if self.Controller then
		self.Controller:Stop(p and p * GameState.TimeScale)
	end

	return self
end

function Animation:Pause()
	self:AdjustSpeed(0)

	return self
end

function Animation:ScaleAnimationToTime(p: number)
	if p < 0 then
		warn("Time must be positive")
	elseif self.Controller.Length == 0 then
		warn("AnimationTrack length is 0, cannot scale speed")
	end

	self:AdjustSpeed(p == 0 and 0 or self.Controller.Length / p)
end

function Animation:AdjustSpeed(speed: number)
	self.Speed = speed

	if self.Controller then
		setSpeed(self, self.Controller, (self:IsTimeScaled() and GameState.TimeScale or 1) * speed) -- inferred equivalent call
		self.Controller:SetAttribute("Speed", speed)
		self.Length = self.Controller.Length
	end

	return self
end

function Animation:AdjustWeight(p: number)
	if self.Controller then
		self.Controller:AdjustWeight(p)
	end
end

if not RunService:IsClient() then
	GameState.Replicator:GetStateChangedSignal("TimeScale"):Connect(function(p: number)
		for k, v3 in v do
			local v4 = v3:IsTimeScaled() and p or 1

			k:AdjustSpeed(k:GetAttribute("Speed") * v4)
		end
	end)

	return Animation
end

TimeField.onRefresh(function()
	for k, v3 in v do
		refreshField(k, v3)
	end
end)

GameState:GetState():andThen(function()
	GameState.Replicator:GetStateChangedSignal("TimeScale"):Connect(function(p: number)
		for k, v3 in v do
			local v4 = v3:IsTimeScaled() and p or 1

			setSpeed(v3, k, k:GetAttribute("Speed") * v4) -- inferred equivalent call
		end
	end)
end)
return Animation