local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local memo = React.memo
local createElement = React.createElement

local function SelectedModifiersFrame(props)
	local scale, v = ReactFlow.useSpring({ target = 0, start = 0, damper = 0.7, speed = 12 })

	local v2, v3 = ReactFlow.useSpring({ target = 1, start = 1, damper = 0.8, speed = 13 })

	local v4, v5 = ReactFlow.useSpring({ target = 1, start = 1, damper = 0.8, speed = 7 })

	local v6 = useTransparencyModifier(v4)

	React.useEffect(function()
		if props.visible then
			v({ target = 1 })
			v5({ target = 0 })
			v3({ target = -1 })
		else
			v({ target = 0 })
			v5({ target = 1 })
			v3({ target = 1 })
		end
	end, { props.visible })

	local udim = not useMediaQuery("large") and UDim2.fromOffset(40, 40) or UDim2.fromOffset(70, 70)

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(158, 158, 158),
		Position = v2:map(function(p)
			return UDim2.fromScale(0.5, 0.64 + p + 1)
		end),
		Size = UDim2.fromScale(0.956381, 0.257594),
		BackgroundTransparency = v6(0)
	}, {
		uICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.02, 0) }),
		uIScale = React.createElement("UIScale", { Scale = scale }),
		uIStroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(53, 53, 53),
			Thickness = 2,
			Transparency = v6(0)
		}),
		scrollingFrame = React.createElement("ScrollingFrame", {
			Active = true,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BottomImage = "rbxassetid://3062505976",
			MidImage = "rbxassetid://3062506202",
			Position = UDim2.fromScale(0.00349683, 0.209858),
			ScrollBarImageColor3 = Color3.fromRGB(90, 90, 90),
			ScrollBarThickness = 10,
			Size = UDim2.fromScale(0.977096, 0.752871),
			TopImage = "rbxassetid://3062506445",
			VerticalScrollBarPosition = Enum.VerticalScrollBarPosition.Left,
			ZIndex = 4,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new()
		}, {
			uIPadding = React.createElement("UIPadding", { PaddingLeft = UDim.new(0, 12) }),
			icons = createElement(React.Fragment, nil, props.modifiers),
			uIGridLayout = React.createElement("UIGridLayout", {
				CellPadding = UDim2.fromOffset(12, 12),
				CellSize = udim,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		}),
		uIPadding = React.createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 5),
			PaddingLeft = UDim.new(0, 5),
			PaddingRight = UDim.new(0, 5),
			PaddingTop = UDim.new(0, 5)
		}),
		uIGradient = React.createElement("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.76875),
				NumberSequenceKeypoint.new(0.275498, 0.86875),
				NumberSequenceKeypoint.new(0.499414, 0.75625),
				NumberSequenceKeypoint.new(0.780188, 0.91875),
				NumberSequenceKeypoint.new(1, 1)
			})
		}),
		title = React.createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			Position = UDim2.fromScale(0.516884, 0.0898614),
			RichText = true,
			Size = UDim2.fromScale(0.802365, 0.169811),
			Text = `<b>Selected Modifiers</b> ({tbl.count(props.modifiers)}/{props.total})`,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			TextTransparency = v6(0)
		})
	})
end

return memo(SelectedModifiersFrame)