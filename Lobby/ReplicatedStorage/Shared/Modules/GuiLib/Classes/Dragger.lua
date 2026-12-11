local parent = script.Parent.Parent
local LazyLoader = require(parent:WaitForChild("LazyLoader"))

game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local set = { [Enum.UserInputType.MouseButton1] = true, [Enum.UserInputType.Touch] = true }

local set2 = { [Enum.UserInputType.MouseMovement] = true, [Enum.UserInputType.Touch] = true }

local Dragger = {}
Dragger.__index = Dragger
Dragger.__type = "Dragger"

function Dragger.__tostring(_)
	return Dragger.__type
end

function Dragger.new(element)
	local self = setmetatable({}, Dragger)

	self._Maid = LazyLoader.Utilities.Maid.new()
	self._DragBind = Instance.new("BindableEvent")
	self._StartBind = Instance.new("BindableEvent")
	self._StopBind = Instance.new("BindableEvent")

	self.Element = element
	self.IsDragging = false
	self.DragChanged = self._DragBind.Event
	self.DragStart = self._StartBind.Event
	self.DragStop = self._StopBind.Event

	init(self)

	return self
end

function init(state)
	local element = state.Element
	local maid = state._Maid
	local dragBind = state._DragBind
	local v = Vector3.new()

	maid:Mark(state._DragBind)
	maid:Mark(state._StartBind)
	maid:Mark(state._StopBind)

	maid:Mark(element.InputBegan:Connect(function(input)
		if set[input.UserInputType] then
			v = input.Position
			state.IsDragging = true
			state._StartBind:Fire()
		end
	end))

	maid:Mark(UserInputService.InputEnded:Connect(function(input)
		if set[input.UserInputType] then
			state.IsDragging = false
			state._StopBind:Fire()
		end
	end))

	maid:Mark(UserInputService.InputChanged:Connect(function(input, _)
		if state.IsDragging and set2[input.UserInputType] then
			local v2 = input.Position - v
			v = input.Position
			dragBind:Fire(element, input, v2)
		end
	end))
end

function Dragger:Destroy()
	self._Maid:Sweep()
	self.DragChanged = nil
	self.DragStart = nil
	self.DragStop = nil
	self.Element = nil
end

return Dragger