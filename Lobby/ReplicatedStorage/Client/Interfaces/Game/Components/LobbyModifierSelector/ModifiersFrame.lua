local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ModifierButton = require(script.Parent.ModifierButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local memo = React.memo
local createElement = React.createElement

local function ModifiersFrame(props)
	local scale, v = ReactFlow.useSpring({ target = 0, start = 0, damper = 0.7, speed = 14 })

	local v2, v3 = ReactFlow.useSpring({ target = 1, start = 1, damper = 0.8, speed = 7 })

	local udim = not useMediaQuery("large") and UDim2.fromOffset(60, 60) or UDim2.fromOffset(100, 100)

	local v4 = useTransparencyModifier(v2)

	React.useEffect(function()
		if props.visible then
			v({ target = 1 })
			v3({ target = 0 })
		else
			v({ target = 0 })
			v3({ target = 1 })
		end
	end, { props.visible })

	local children = {}

	for _, modifier in props.modifiers do
		children[modifier.name] = createElement(ModifierButton, modifier)
	end

	return createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.164034),
			Size = UDim2.fromScale(0.956381, 0.456865)
		},
		{
			UIScale = createElement("UIScale", { Scale = scale }),
			uICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.02, 0) }),
			uIStroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(53, 53, 53),
				Thickness = 2,
				Transparency = v4(0)
			}),
			scrollingFrame = React.createElement("ScrollingFrame", {
				Active = true,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BottomImage = "rbxassetid://3062505976",
				MidImage = "rbxassetid://3062506202",
				ScrollBarImageColor3 = Color3.fromRGB(90, 90, 90),
				ScrollBarThickness = 10,
				Size = UDim2.fromScale(0.983108, 0.973404),
				TopImage = "rbxassetid://3062506445",
				VerticalScrollBarPosition = Enum.VerticalScrollBarPosition.Left,
				ZIndex = 4,
				BorderSizePixel = 0,
				ref = props.holderRef,
				CanvasSize = UDim2.new()
			}, {
				uIGridLayout = React.createElement("UIGridLayout", {
					CellPadding = UDim2.fromOffset(12, 12),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					CellSize = udim
				}),
				frames = createElement(React.Fragment, nil, children)
			}),
			uIPadding = React.createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 5),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5),
				PaddingTop = UDim.new(0, 5)
			})
		}
	)
end

return memo(ModifiersFrame)