local parent = script.Parent.Parent
local LazyLoader = require(parent:WaitForChild("LazyLoader"))

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Thumbstick2 = Enum.KeyCode.Thumbstick2

local Slider = {}
Slider.__index = Slider
Slider.__type = "Slider"

function Slider.__tostring(_)
	return Slider.__type
end

function Slider.new(frame, value)
	local self = setmetatable({}, Slider)

	self._Maid = LazyLoader.Utilities.Maid.new()
	self._Spring = LazyLoader.Utilities.Spring.new(2, 0.1, 1, 0)
	self._Axis = value and string.lower(value) or "x"
	self._ChangedBind = Instance.new("BindableEvent")
	self._ClickedBind = Instance.new("BindableEvent")

	self.Interval = 0
	self.IsActive = true
	self.TweenClick = true
	self.Inverted = false

	self.Frame = frame
	self.Changed = self._ChangedBind.Event
	self.Clicked = self._ClickedBind.Event
	self.DragStart = nil
	self.DragStop = nil

	init(self)
	self:Set(0.5)

	return self
end

function init(object)
	local frame = object.Frame

	local slider = frame.Slider
	local _parent = frame.Parent

	local axis = object._Axis
	local maid = object._Maid
	local spring = object._Spring
	local dragger = LazyLoader.Classes.Dragger.new(slider)

	object.DragStart = dragger.DragStart
	object.DragStop = dragger.DragStop

	maid:Mark(frame)
	maid:Mark(object._ChangedBind)
	maid:Mark(object._ClickedBind)
	maid:Mark(function()
		dragger:Destroy()
	end)

	local function setUdim2(p, p2)
		if axis == "y" then
			p2, p = p, p2
		end

		return UDim2.new(p, 0, p2, 0)
	end

	local v = -1
	local v2 = nil
	local v3 = nil
	local function updateBounds() -- 1 equivalent call inferred from this helper
		v2, v3 = getBounds(object)

		v = -1
	end

	updateBounds() -- inferred equivalent call
	maid:Mark(frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateBounds))
	maid:Mark(frame:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateBounds))
	maid:Mark(frame:GetPropertyChangedSignal("Parent"):Connect(updateBounds))

	local v4 = 0
	local v5 = 0
	local flag = false

	maid:Mark(slider.SelectionGained:Connect(function()
		flag = true
	end))

	maid:Mark(slider.SelectionLost:Connect(function()
		flag = false
	end))

	maid:Mark(UserInputService.InputChanged:Connect(function(input, gameProcessed)
		if gameProcessed and input.KeyCode == Thumbstick2 then
			local position = input.Position
			v4 = math.abs(position[axis]) > 0.35 and math.sign(position[axis]) or 0
		end
	end))

	maid:Mark(dragger.DragChanged:Connect(function(_, p, _)
		if object.IsActive then
			object:Set((p.Position[axis] - v2) / v3, object.TweenClick)
		end
	end))

	maid:Mark(frame.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local v6 = (input.Position[axis] - v2) / v3
			object._ClickedBind:Fire((math.clamp(v6, 0, 1)))

			if object.IsActive then
				object:Set(v6, object.TweenClick)
			end
		end
	end))

	maid:Mark(RunService.RenderStepped:Connect(function(dt)
		if flag then
			local now = tick()

			if object.Interval <= 0 then
				object:Set(object:Get() + v4 * 0.01 * dt * 60)
			elseif now - v5 > 0.1 then
				v5 = now
				object:Set(object:Get() + object.Interval * v4)
			end
		end

		spring:Update(dt)
		local x = spring.x

		if x ~= v then
			local v6 = (v2 + x * v3 - frame.AbsolutePosition[axis]) / frame.AbsoluteSize[axis]
			local v7 = 0.5

			if axis == "y" then
				v7, v6 = v6, v7
			end

			slider.Position = UDim2.new(v6, 0, v7, 0)
			object._ChangedBind:Fire(object:Get())
			v = x
		end
	end))
end

function getBounds(p)
	local frame = p.Frame
	local slider = frame.Slider
	local axis = p._Axis

	return
		frame.AbsolutePosition[axis] + slider.AbsoluteSize[axis] / 2,
		frame.AbsoluteSize[axis] - slider.AbsoluteSize[axis]
end

function Slider:Get()
	local x = self._Spring.x

	if self.Inverted then
		x = 1 - x
	end

	return x
end

function Slider:Set(value, p)
	local spring = self._Spring
	local v = math.clamp(value, 0, 1)

	if self.Interval > 0 then
		v = math.floor(v / self.Interval + 0.5) * self.Interval
	end

	spring.t = v
	spring.instant = not p
end

function Slider:Destroy()
	self._Maid:Sweep()

	self.Changed = nil
	self.Clicked = nil
	self.StartDrag = nil
	self.StopDrag = nil
	self.Frame = nil
end

return Slider