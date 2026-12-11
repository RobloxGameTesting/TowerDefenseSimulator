local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement

return function(props)
	local v, v2 = useSpring(0, 1, 40, true)
	local v3, v4 = useSpring(0, 1, 40, true)

	local joinBindings = React.joinBindings({ v, v3 })

	local v5 = useSound("HoverHotbar")
	local v6 = useSound("Click")

	return createElement("ImageButton", {
		Image = props.icon,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ImageColor3 = props.iconColor or Color3.fromRGB(255, 255, 255),
		ImageTransparency = props.iconTransparency or 0,
		BackgroundColor3 = props.color or Color3.fromRGB(24, 24, 24),
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(100, 20),
		[React.Event.MouseEnter] = function()
			v5()
			v2(1)
		end,
		[React.Event.MouseLeave] = function()
			v5()
			v2(0)
		end,
		[React.Event.MouseButton1Down] = function()
			v4(1)
		end,
		[React.Event.MouseButton1Up] = function()
			v4(0)
		end,
		[React.Event.Activated] = function()
			v6()
			props.activate()
		end
	}, {
		scale = createElement("UIScale", {
			Scale = joinBindings:map(function(list)
				return 1 + list[1] * (1 - list[2]) * 0.1 - list[2] * 0.1
			end)
		}),
		uICorner = createElement("UICorner"),
		uIGradient = createElement("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.2, 0),
				NumberSequenceKeypoint.new(1, 0.2)
			})
		}),
		stroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(115, 116, 128),
			LineJoinMode = Enum.LineJoinMode.Round,
			Transparency = 0
		})
	})
end