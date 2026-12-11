local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local TagObserver = require(ReplicatedStorage.Shared.Modules.TagObserver)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local v = {}
local v2 = {}

local bindableEvent = Instance.new("BindableEvent")

local ClockReplicator = {}
ClockReplicator.__index = ClockReplicator

local function animateScale(instance, scale: number)
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = instance:GetScale()
	numberValue.Changed:Connect(function(p)
		instance:ScaleTo(p)
	end)

	local tween = TweenService:Create(numberValue, TweenInfo.new(0.4, Enum.EasingStyle.Cubic), {
		Value = scale
	})

	tween:Play()
	tween.Completed:Connect(function()
		numberValue:Destroy()
	end)
end

local function hookAttributes(instance, object)
	for k, v3 in instance:GetAttributes() do
		object[k] = v3
	end

	local attributeChangedConnection = instance.AttributeChanged:Connect(function(attributeName)
		object[attributeName] = instance:GetAttribute(attributeName)
		v2[object] = true
	end)

	return function()
		if attributeChangedConnection then
			attributeChangedConnection:Disconnect()
			attributeChangedConnection = nil
		end
	end
end

local function fromDuration(p: number)
	return {
		days = Math.floor(p / 86400),
		hours = Math.floor(p / 3600) % 24,
		minutes = Math.floor(p / 60) % 60,
		seconds = Math.floor(p % 60)
	}
end

local function fromYPivot(basePivot: CFrame, mapped: number) -- 3 equivalent calls inferred from this helper
	local cframe = CFrame.new(basePivot.Position)
	local eulerAnglesXYZ, v3 = basePivot:ToEulerAnglesXYZ()

	return cframe * CFrame.fromEulerAnglesXYZ(eulerAnglesXYZ, v3, Math.rad(mapped))
end

function ClockReplicator.GetClockFromInstance(p)
	return v[p]
end

function ClockReplicator.WaitForClockInstance(p)
	return Promise.new(function(callback, _, callback2)
		local eventConnection = nil

		callback2(function()
			if eventConnection then
				eventConnection:Disconnect()
				eventConnection = nil
			end
		end)

		if v[p] then
			callback(v[p])
		end

		eventConnection = bindableEvent.Event:Connect(function(p2)
			if p2 == p then
				eventConnection:Disconnect()
				eventConnection = nil

				callback(v[p2])
			end
		end)
	end)
end

function ClockReplicator.Hook(instance)
	local object = setmetatable({}, ClockReplicator)

	object.Maid = Maid.new()

	object.Instance = instance
	object.Scale = instance:GetScale()

	object.Enabled = true
	object.Finished = false

	object.Finishes = DateTime.fromUniversalTime(2024, 10, 23, 19).UnixTimestamp
	object.Ticks = 0

	object.Hands = {}
	object.Values = {}
	object.Parts = {}

	object.Center = instance:WaitForChild("Center")
	object.Counterdown = instance:WaitForChild("Countdown")

	object.Smoke = object.Counterdown:WaitForChild("Smoke")

	object.UIContainer = object.Counterdown:WaitForChild("SurfaceGui")
	object.UICounter = object.UIContainer:WaitForChild("Counter")

	object.Maid:Mark(hookAttributes(instance, object))

	for _, childName in { "Hours", "Minutes", "Seconds" } do
		local child = instance:WaitForChild(childName)
		local cframeValue = Instance.new("CFrameValue")

		object.Hands[childName] = child
		object.Values[childName] = cframeValue

		child.PivotOffset = child.CFrame:ToObjectSpace(object.Center.CFrame)

		cframeValue.Value = child:GetPivot()
		cframeValue:SetAttribute("BasePivot", cframeValue.Value)

		cframeValue.Changed:Connect(function(cframe)
			child:PivotTo(cframe)
		end)
	end

	for _, part in object.Instance:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		part:SetAttribute("Transparency", part.Transparency)

		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false

		object.Parts[part] = true
	end

	v[instance] = object
	v2[object] = true

	bindableEvent:Fire(instance)

	return function()
		v2[object] = nil
		v[instance] = nil

		table.clear(object.Hands)
		table.clear(object.Values)
		table.clear(object.Parts)

		object.Maid:Sweep()
	end
end

function ClockReplicator:Toggle(enabled: boolean, flag: boolean?)
	self.UIContainer.Enabled = enabled
	self.Smoke.Enabled = enabled

	if not enabled then
		self.Smoke:Clear()
	end

	if flag then
		animateScale(self.Instance, enabled and self.Scale or self.Scale * 1.2)

		for k in self.Parts do
			TweenService:Create(k, TweenInfo.new(0.4, Enum.EasingStyle.Cubic), {
				Transparency = enabled and k:GetAttribute("Transparency") or 1
			}):Play()
		end

		if workspace.CurrentCamera then
			local cframe = workspace.CurrentCamera.CFrame

			if cframe.LookVector:Dot(self.Center.Position - cframe.Position) > 50 then
				Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
			end

			if self.Center:FindFirstChild("Complete") then
				self.Center.Complete:Play()
			end
		end
	else
		self.Instance:ScaleTo(enabled and self.Scale or self.Scale * 1.2)

		for k in self.Parts do
			k.Transparency = enabled and k:GetAttribute("Transparency") or 1
		end
	end
end

function ClockReplicator:Step(p: number): boolean
	local finished = self.Finished
	self.Finished = (self.Finishes or 0) < p

	local lastState = self.Enabled ~= true or self.Finished

	if self._lastState ~= lastState then
		self._lastState = lastState
		self:Toggle(not lastState, not finished and self.Finished)
	end

	if lastState then
		return false
	end

	local lastTime = (self.Finishes or 0) - p

	local v3 = fromDuration(tick())
	local v4 = fromDuration(lastTime)

	if self._lastTime == lastTime then
		return true
	end

	self._lastTime = lastTime

	local tick = self.Instance.Base:FindFirstChild("Tick") and self.Instance.Base:FindFirstChild("Tick")

	if tick then
		local tickSound = tick:Clone()
		tickSound.Name = "TickSound"
		tickSound.Parent = self.Instance.Base
		tickSound.PlaybackSpeed = self.Ticks % 2 == 0 and 0.6 or 1
		tickSound:Play()
		game.Debris:AddItem(tickSound, tickSound.TimeLength or 2)
	end

	self.Ticks += 1

	spr.target(self.Values.Hours, 0.6, 4, {
		Value = fromYPivot(self.Values.Hours:GetAttribute("BasePivot"), Math.map(v3.hours % 12, 0, 12, 0, 360)) -- inferred equivalent call
	})

	spr.target(self.Values.Minutes, 0.6, 4, {
		Value = fromYPivot(self.Values.Minutes:GetAttribute("BasePivot"), Math.map(v3.minutes, 0, 60, 0, 360)) -- inferred equivalent call
	})

	spr.target(self.Values.Seconds, 0.6, 4, {
		Value = fromYPivot(self.Values.Seconds:GetAttribute("BasePivot"), Math.map(v3.seconds, 0, 60, 0, 360)) -- inferred equivalent call
	})

	local uiCounter = self.UICounter
	local text

	if v4.days > 0 then
		text = string.format("%02d:%02d:%02d:%02d", v4.days, v4.hours, v4.minutes, v4.seconds)
	else
		text = string.format("%02d:%02d:%02d", v4.hours, v4.minutes, v4.seconds)
	end

	uiCounter.Text = text

	return true
end

RunService.Heartbeat:Connect(function(_)
	local floor = Math.floor(workspace:GetServerTimeNow())

	for k in v2 do
		if not k:Step(floor) then
			v2[k] = nil
		end
	end
end)

TagObserver("CLOCK", function(model)
	if model:IsA("Model") then
		return ClockReplicator.Hook(model)
	end

	warn(`WARNING: Clock "{model:GetFullName()}" must be a model!`)
end)

return ClockReplicator