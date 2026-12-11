local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(props)
	local v = props.Title ~= "Abilities"

	local v2 = {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(121, 121, 121),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -4, 0, 0),
		LayoutOrder = props.LayoutOrder
	}
	local v3 = {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		title = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 32)
			},
			{
				textLabel = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Text = props.Title,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 24,
					TextXAlignment = Enum.TextXAlignment.Left,
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 8, 0.5, 0),
					Size = UDim2.fromScale(0.5, 0.8)
				}),
				frame = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundColor3 = Color3.fromRGB(121, 121, 121),
					BorderSizePixel = 0,
					Position = UDim2.new(0.5, 0, 1, 2),
					Size = UDim2.new(0.9, 0, 0, 2)
				})
			}
		),
		content = 0
	}

	local v4 = {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2
	}

	local v5 = { CellPadding = UDim2.fromOffset(8, 8), CellSize = 0, SortOrder = 0 }
	local cellSize

	if v then
		cellSize = UDim2.new(0.5, -4, 0, 64)
	else
		cellSize = UDim2.new(1, 0, 0, 64)
	end

	v5.CellSize = cellSize
	v5.SortOrder = Enum.SortOrder.LayoutOrder
	v3.content = createElement("Frame", v4, {
		uiGridLayout = createElement("UIGridLayout", v5),
		components = React.createElement(React.Fragment, {}, props.children or {})
	})
	return createElement("Frame", v2, v3)
end