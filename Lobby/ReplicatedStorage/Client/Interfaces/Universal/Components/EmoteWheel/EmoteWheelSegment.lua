local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement
local useEffect = React.useEffect

local function EmoteWheelSegment(props)
	local rotation = props.Rotation or 180
	local index = props.index or 1
	local transparency = props.transparency
	local visible = props.Visible
	local size = props.Size

	local imageColor, v = useSpring(Color3.fromRGB(28, 35, 42), 1, 20, true)
	local imageTransparency, v2 = useSpring(1, 1, 40, true)

	local scale, v3 = useSpring(1, 0.5, 20, true)
	local v4, v5 = useSpring(0, 1, 25 - (index - 1) * 2, true)

	useReactBindings(function(_)
		v5(props.Visible and 1 or 0)
	end, { visible }, {})

	useEffect(function()
		if props.selected then
			v(Color3.new(1, 1, 1))
			v3(1.1)
			v2(0.5)
		else
			v(Color3.fromRGB(28, 35, 42))
			v3(1)
			v2(1)
		end
	end, { props.selected })

	return createElement("Frame", {
		Size = React.joinBindings({ size, v4 }):map(function(list)
			local v6, v7 = unpack(list)
			return UDim2.fromOffset(v6.X * 0.5 * v7, v6.Y * 0.5 * v7)
		end),
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		Rotation = rotation,
		BackgroundTransparency = 1
	}, {
		scale = createElement("UIScale", { Scale = scale }),
		container = createElement("ImageLabel", {
			Image = "rbxassetid://18639637967",
			ImageColor3 = imageColor,
			ImageTransparency = transparency:map(function(p)
				return 1 - 0.8 * p
			end),
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1)
		}, {
			color = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 212, 255)),
					ColorSequenceKeypoint.new(0.83, Color3.fromRGB(51, 194, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(43, 124, 255))
				}),
				Rotation = 99
			}),
			content = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.91),
				Rotation = -rotation,
				Size = UDim2.fromScale(0.4, 0.4)
			}, {
				constraint = createElement("UIAspectRatioConstraint"),
				children = createElement(React.Fragment, {}, props.children or {})
			})
		}),
		shadow = createElement("ImageLabel", {
			Image = "rbxassetid://18639637967",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = imageTransparency,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = imageTransparency:map(function(p)
				local v6 = (1 - p) / 0.5
				return UDim2.new(0.5, v6 * 3, 0.5, v6 * -3)
			end),
			Size = UDim2.fromScale(1, 1),
			ZIndex = -1
		})
	})
end

return React.memo(EmoteWheelSegment)