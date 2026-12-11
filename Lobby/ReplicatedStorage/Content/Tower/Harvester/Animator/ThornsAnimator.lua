local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local ThornProperties = require(script.Parent.ThornProperties)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local ThornsAnimator = {}
ThornsAnimator.__index = ThornsAnimator

local function cancelThread(thread: thread?) -- 3 equivalent calls inferred from this helper
	if thread and thread ~= coroutine.running() and coroutine.status(thread) ~= "dead" then
		task.cancel(thread)
	end
end

function ThornsAnimator.new(tower, radius: number, cframes, growthTime: number)
	local object = setmetatable({
		Tower = tower,
		_radius = radius,
		_cframes = cframes,
		_growthTime = growthTime,
		_segments = table.create(#cframes),
		_maid = Maid.new(),
		_destroyed = false,
		_started = false,
		_removing = false,
		OnDestroy = Signal.new()
	}, ThornsAnimator)

	object._maid:Mark(function()
		cancelThread(object._growthThread) -- inferred equivalent call
		cancelThread(object._removalThread) -- inferred equivalent call
	end)
	object._maid:Mark(object.OnDestroy)
	return object
end

function ThornsAnimator:_properties(cframe: CFrame, p: number)
	local v = ThornProperties[self.Tower.Model.Name] or ThornProperties.Default
	local v2 = self.Tower:GetLevel() >= 5 and "Max" or "Base"
	local v3 = v[v2] or ThornProperties.Default[v2]
	local v4 = {
		radius = self._radius,
		cframe = cframe,
		growthTime = self._growthTime,
		baseColor = 0,
		thornsColor = 0,
		brightness = 0,
		material = 0
	}
	local baseColor

	if v3.BaseEndColor then
		baseColor = v3.BaseColor:Lerp(v3.BaseEndColor, p)
	else
		baseColor = v3.BaseColor
	end

	v4.baseColor = baseColor
	local thornsColor

	if v3.ThornsEndColor then
		thornsColor = v3.ThornsColor:Lerp(v3.ThornsEndColor, p)
	else
		thornsColor = v3.ThornsColor
	end

	v4.thornsColor = thornsColor
	local brightness

	if v3.ThornsEndBrightness then
		brightness = v3.ThornsBrightness + (v3.ThornsEndBrightness - v3.ThornsBrightness) * p
	else
		brightness = v3.ThornsBrightness
	end

	v4.brightness = brightness

	v4.material = v3.Material
	return v4
end

function ThornsAnimator:Play()
	if self._destroyed or self._started or self._removing then
		return
	end

	self._started = true
	self._growthThread = task.spawn(function()
		for k, cframe in self._cframes do
			if self._destroyed or self._removing then
				return
			end

			local properties = self:_properties(cframe, k / #self._cframes)
			local vines, reverse = EffectsController.CreateVines(properties)

			if self._destroyed or self._removing then
				vines:Destroy()
				return
			end

			table.insert(self._segments, { model = vines, reverse = reverse })
			self._maid:Mark(vines)
			TimescaleUtilities.Wait(self._growthTime)
		end

		self._growthThread = nil
	end)
end

function ThornsAnimator:Remove()
	if self._destroyed or self._removing then
		return
	end

	self._removing = true
	cancelThread(self._growthThread) -- inferred equivalent call
	self._growthThread = nil
	self._removalThread = task.spawn(function()
		for i = #self._segments, 1, -1 do
			if self._destroyed then
				return
			end

			self._segments[i].reverse(0.5)
			TimescaleUtilities.Wait(0.375)
		end

		TimescaleUtilities.Wait(0.5)
		self._removalThread = nil
		self:Destroy()
	end)
end

function ThornsAnimator:Destroy()
	if self._destroyed then
		return
	end

	self._destroyed = true
	self.OnDestroy:Fire()
	self._maid:Sweep()
	table.clear(self._segments)
end

return ThornsAnimator