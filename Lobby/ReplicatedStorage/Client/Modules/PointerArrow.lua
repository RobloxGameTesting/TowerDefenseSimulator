local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local PointerArrow = {}
PointerArrow.__index = PointerArrow

local pointerArrow = ReplicatedStorage.Assets.Models.PointerArrow
local v = {}

local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

function PointerArrow.new(vector3: Vector3, value: number?)
	local object = setmetatable({}, PointerArrow)

	object._maid = Maid.new()

	local clone = pointerArrow:Clone()

	object._arrow = clone
	object._scale = 0
	object._distance = value or 20
	object._arrowSize = object._arrow.Size
	object._targetPosition = vector3 or Vector3.new(0, 0, 0)
	object._enabled = false

	object.Reached = Signal.new()

	v[object] = true
	object._maid:Mark(function()
		object:SetEnabled(false)
		task.delay(1, function()
			clone:Destroy()
			v[object] = nil
		end)
	end)

	clone.Parent = workspace
	spr.target(object, 1, 1, { _scale = 1 })

	return object
end

function PointerArrow:SetEnabled(enabled: boolean)
	if self._enabled == enabled then
		return
	end

	if not enabled then
		self.Reached:Fire()
	end

	self._arrow.Sparkles.Enabled = enabled
	self._enabled = enabled
	spr.target(self._arrow, 1, 5, {
		Transparency = enabled and 0 or 1
	})
end

function PointerArrow:Step(_: number, vector3: Vector3)
	self._arrow.Size = self._arrowSize * self._scale

	self._arrow.CFrame = CFrame.new(vector3, self._targetPosition) * CFrame.new(0, 0, -self._scale * 4)

	self:SetEnabled((self._targetPosition - vector3).Magnitude > self._distance)
end

function PointerArrow.clear()
	for k in pairs(v) do
		k:Destroy()
	end

	v = {}
end

function PointerArrow:Destroy()
	if self._maid then
		self._maid:Sweep()
		self._maid = nil
	end
end

Scheduler.add("PointArrowStep", RunService.Heartbeat, function(p)
	local position = Players.LocalPlayer.Character
		and Players.LocalPlayer.Character.PrimaryPart
		and Players.LocalPlayer.Character.PrimaryPart.Position

	if not position then
		return
	end

	for k in pairs(v) do
		k:Step(p, position)
	end
end)

return PointerArrow