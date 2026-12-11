local Dependencies = require(script.Parent.Parent.Dependencies)
local react = Dependencies.get("React")
local reactFlow = Dependencies.get("ReactFlow")

local useAnimation = reactFlow.useAnimation

local memo = react.memo
local createElement = react.createElement
local useState = react.useState

local rbxassetfontsfamiliesGothamSSmjson = Font.new(
	"rbxasset://fonts/families/GothamSSm.json",
	Enum.FontWeight.Medium,
	Enum.FontStyle.Normal
)

return memo(function(props)
	local state, setState = useState(false)
	local isHighlighted = props.isHighlighted or state

	local v = useAnimation({
		backgroundTransparency = reactFlow.Tween({
			target = isHighlighted and 0.5 or 0.85,
			info = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		}),
		barTransparency = reactFlow.Tween({
			target = isHighlighted and 0 or 0.7,
			info = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		}),
		textTransparency = reactFlow.Tween({
			target = isHighlighted and 0 or 0.3,
			info = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		})
	}, { isHighlighted })

	return createElement("TextButton", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = "",
		LayoutOrder = props.layoutOrder,
		[react.Event.Activated] = props.onActivated,
		[react.Event.MouseEnter] = function()
			setState(true)
		end,
		[react.Event.MouseLeave] = function()
			setState(false)
		end
	}, {
		Background = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = v.backgroundTransparency,
			BorderSizePixel = 0,
			ZIndex = 0
		}, {
			UIGradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.4),
					NumberSequenceKeypoint.new(0.5, 0.1),
					NumberSequenceKeypoint.new(0.8, 0.4),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) })
		}),
		Bar = createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(0, 4, 1, -4),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = v.barTransparency,
			BorderSizePixel = 0
		}, {
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 2) })
		}),
		Label = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.new(0, 20, 0, 0),
			Size = UDim2.new(1, -36, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			FontFace = rbxassetfontsfamiliesGothamSSmjson,
			TextSize = 18,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextTransparency = v.textTransparency,
			Text = props.text,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center
		}),
		Padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8)
		})
	})
end)