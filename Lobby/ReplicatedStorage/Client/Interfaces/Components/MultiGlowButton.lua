local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)

local Event = React.Event
local Spring = ReactFlow.Spring

local useBinding = React.useBinding
local useState = React.useState
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local createElement = React.createElement
return (React.memo(function(props)
	local background = props.background or 77004607150620
	local transparency = props.transparency or useBinding(0)
	local clicked = props.clicked

	local state, setState = useState(false)
	local v, v2 = useGroupAnimation({
		pressing = useAnimation({
			scale = Spring({ target = 0.95, speed = 30, damper = 0.6 })
		}),
		hovering = useAnimation({
			scale = Spring({ target = 1.05, speed = 30, damper = 0.6 })
		}),
		idle = useAnimation({
			scale = Spring({ target = 1, speed = 30, damper = 0.6 })
		})
	}, { scale = 1 })

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Position = props.Position or UDim2.fromScale(0.905, 0.364),
		Size = props.Size or UDim2.fromScale(0.159, 0.0821),
		ZIndex = props.ZIndex or 2,
		LayoutOrder = props.LayoutOrder or 1,
		BackgroundTransparency = 1
	}, {
		button = createElement("ImageButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = v.scale:map(function(p)
				return UDim2.fromScale(p, p)
			end),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.999,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			ScaleType = Enum.ScaleType.Fit,
			[Event.MouseButton1Down] = function()
				if state then
					v2("pressing")
				end
			end,
			[Event.MouseButton1Up] = function()
				if state then
					v2("hovering")
				else
					v2("idle")
				end

				if state and clicked then
					clicked()
				end
			end,
			[Event.MouseEnter] = function()
				setState(true)
				v2("hovering")
			end,
			[Event.MouseLeave] = function()
				setState(false)
				v2("idle")
			end
		}, {
			scale = createElement("UIScale", { Scale = v.scale }),
			bG = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0.999,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Image = `rbxassetid://{background}`,
				ImageTransparency = transparency,
				ImageColor3 = props.color,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1.21, 1.68),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(91, 91, 91, 91),
				ZIndex = 1
			}),
			content = createElement(
				"Frame",
				{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2 },
				props.children
			)
		})
	})
end))