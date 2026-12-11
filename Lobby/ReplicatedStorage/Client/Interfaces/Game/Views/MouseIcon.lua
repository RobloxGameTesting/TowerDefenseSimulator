local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local MouseCursorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.MouseCursorStore)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local useAtomBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtomBinding)
local useEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)
local useMouse = require(ReplicatedStorage.Client.Interfaces.Hooks.useMouse)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(p)
	p.setDisplayOrder(9999999)

	local v, v2 = useMouse()
	local image = useAtomBinding(MouseCursorStore.getCurrent)
	local v3, v4 = useSpring(0, 0.6, 30, true)

	useReactBindings(function(p2)
		UserInputService.MouseIconEnabled = p2 == ""
	end, { image })

	local mapped = React.joinBindings({ v, v2 }):map(function(list)
		return UDim2.fromOffset(list[1], list[2])
	end)

	useEvent(UserInputService.InputBegan, function(p2, _: boolean)
		if p2.UserInputType == Enum.UserInputType.MouseButton1 then
			v4(1)
		end
	end)

	useEvent(UserInputService.InputEnded, function(p2, _: boolean)
		if p2.UserInputType == Enum.UserInputType.MouseButton1 then
			v4(0)
		end
	end)

	return createElement("ImageLabel", {
		BackgroundTransparency = 1,
		Position = mapped,
		Size = UDim2.fromOffset(32, 32),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Image = image,
		Active = false
	}, {
		ratio = createElement("UIAspectRatioConstraint", {}),
		scale = createElement("UIScale", {
			Scale = v3:map(function(p2)
				return Math.map(p2, 0, 1, 1, 0.75)
			end)
		})
	})
end