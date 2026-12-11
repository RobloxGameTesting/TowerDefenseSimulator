local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MapItem = require(script.Parent.MapItem)

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useState = React.useState

local colors = {
	[Enum2.Difficulty.VeryEasy] = Color3.fromRGB(79, 239, 65),
	[Enum2.Difficulty.Easy] = Color3.fromRGB(72, 198, 95),
	[Enum2.Difficulty.Medium] = Color3.fromRGB(0, 170, 255),
	[Enum2.Difficulty.Normal] = Color3.fromRGB(0, 170, 255),
	[Enum2.Difficulty.Hard] = Color3.fromRGB(255, 56, 56),
	[Enum2.Difficulty.Insane] = Color3.fromRGB(170, 0, 255),
	[Enum2.Difficulty.Event] = Color3.fromRGB(255, 242, 90)
}

local v = {
	[Enum2.Difficulty.VeryEasy] = "Very Easy",
	[Enum2.Difficulty.Easy] = "Easy",
	[Enum2.Difficulty.Medium] = "Normal",
	[Enum2.Difficulty.Normal] = "Normal",
	[Enum2.Difficulty.Hard] = "Hard",
	[Enum2.Difficulty.Insane] = "Insane",
	[Enum2.Difficulty.Event] = "Event"
}

local v2 = {
	[Enum2.Difficulty.VeryEasy] = 0,
	[Enum2.Difficulty.Easy] = 1,
	[Enum2.Difficulty.Medium] = 2,
	[Enum2.Difficulty.Normal] = 2,
	[Enum2.Difficulty.Hard] = 3,
	[Enum2.Difficulty.Insane] = 4,
	[Enum2.Difficulty.Event] = 5
}

return function(props)
	local state, setState = useState(Enum.AutomaticSize.Y)
	local state2, setState2 = useState(UDim2.fromScale(1, 1))
	local state3, setState3 = useState(UDim2.fromScale(1, 1))
	local children = {}

	for k, item in props.Items do
		children[v2[item.Difficulty] .. k] = createElement(MapItem, {
			Icon = "rbxassetid://" .. item.ImageID,
			Title = k,
			DifficultyColor = colors[item.Difficulty],
			Difficulty = v[item.Difficulty],
			OnClick = function()
				if props.OnClick then
					props.OnClick(k)
				end
			end
		})
	end

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Position = props.Position,
		Size = props.Size
	}, {
		background = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.3,
				Size = state3,
				ZIndex = 0
			},
			{
				corner = createElement("UICorner"),
				dropShadow = createElement("ImageLabel", {
					Image = "rbxassetid://9239716855",
					ImageTransparency = 0.2,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(14, 14, 64, 24),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, 14, 1, 14),
					ZIndex = -1
				})
			}
		),
		content = createElement("ScrollingFrame", {
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			ScrollBarThickness = 5,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Selectable = false,
			Size = state2,
			SelectionGroup = false,
			AutomaticSize = state,
			[React.Change.AbsoluteCanvasSize] = function(p)
				if p.AbsoluteCanvasSize.Y > props.MaxSize then
					setState(Enum.AutomaticSize.None)
					setState2(UDim2.new(1, 0, 0, props.MaxSize))
					setState3(UDim2.new(1, 0, 0, props.MaxSize + 5))
				else
					setState(Enum.AutomaticSize.Y)
					setState2(UDim2.fromScale(1, 1))
					setState3(UDim2.new(1, 0, 0, p.AbsoluteSize.Y + 5))
				end
			end
		}, {
			padding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, 8)
			}),
			gridLayout = createElement("UIGridLayout", {
				CellPadding = UDim2.fromOffset(8, 8),
				CellSize = UDim2.fromOffset(98, 98),
				SortOrder = props.SortOrder
			}),
			React.createElement(React.Fragment, {}, children)
		})
	})
end