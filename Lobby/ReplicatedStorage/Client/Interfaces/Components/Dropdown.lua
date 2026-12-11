local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local Event = React.Event

local function strokeThickness(strokeThickness2: number?) -- 1 equivalent call inferred from this helper
	if not strokeThickness2 then
		return 0.02
	end

	if strokeThickness2 > 1 then
		return strokeThickness2 / 100
	end

	return strokeThickness2
end

local function listHeight(p: number, itemHeight: number, itemPadding: number) -- 1 equivalent call inferred from this helper
	return p * itemHeight + math.max(p - 1, 0) * itemPadding
end

local function withHeight(size: UDim2, p: number) -- 1 equivalent call inferred from this helper
	if size.Y.Scale == 0 and size.Y.Offset == 0 then
		return UDim2.new(size.X.Scale, size.X.Offset, 0, p)
	end

	return size
end

local function dropdownItem(props, showCheckboxes: boolean, itemHeight: number, labelTextSize: number, zIndex: number, onItemActivated)
	local disabled = props.Disabled == true
	local color

	if disabled then
		color = Color3.fromRGB(120, 120, 120)
	else
		color = Color3.fromRGB(255, 255, 255)
	end

	local v = {
		AutoButtonColor = not disabled,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder or 1,
		Size = UDim2.new(1, 0, 0, itemHeight),
		Text = "",
		ZIndex = zIndex + 1,
		[Event.Activated] = function()
			if disabled or not onItemActivated then
				return
			end

			onItemActivated(props)
		end
	}

	local v2 = {
		AnchorPoint = Vector2.new(0, 0.5),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Position = 0,
		Size = 0,
		Text = 0,
		TextColor3 = 0,
		TextSize = 0,
		TextTransparency = 0,
		TextXAlignment = 0,
		ZIndex = 0
	}
	local position

	if showCheckboxes then
		position = UDim2.new(0, 40, 0.5, 0)
	else
		position = UDim2.fromScale(0, 0.5)
	end

	v2.Position = position
	v2.Size = UDim2.fromScale(0, 0)
	v2.Text = props.Label
	v2.TextColor3 = color
	v2.TextSize = labelTextSize
	v2.TextTransparency = disabled and 0.25 or 0
	v2.TextXAlignment = Enum.TextXAlignment.Left
	v2.ZIndex = zIndex + 1
	local children = { OptionLabel = createElement("TextLabel", v2), Checkbox = 0, Padding = 0 }
	local checkbox

	if showCheckboxes then
		checkbox = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(itemHeight, itemHeight),
			ZIndex = zIndex + 1
		}, {
			Corner = createElement("UICorner", { CornerRadius = UDim.new(0.176253214, 0) }),
			Stroke = createElement("UIStroke", {
				Color = Color3.fromRGB(51, 51, 51),
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Thickness = 0.02
			}),
			Check = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = "rbxassetid://17275148743",
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(0.8, 0.8),
				Visible = props.Selected == true,
				ZIndex = zIndex + 2
			})
		})
	end

	children.Checkbox = checkbox

	children.Padding = createElement("UIPadding", { PaddingLeft = UDim.new(0, 12) })
	return createElement("TextButton", v, children)
end

return function(props)
	local zIndex = props.ZIndex or 1
	local itemHeight = props.ItemHeight or 30
	local itemPadding = props.ItemPadding or 10
	local labelTextSize = props.LabelTextSize or 22
	local maxHeight = props.MaxHeight or 240
	local scrollBarThickness = props.ScrollBarThickness or 4
	local showCheckboxes = props.ShowCheckboxes == true
	local size = props.Size or UDim2.fromOffset(220, 0)
	local v = listHeight(math.max(#props.Items, 1), itemHeight, itemPadding) + 20 -- inferred equivalent call

	local v2 = math.min(v, maxHeight)
	local v3 = v2 < v
	local v4 = {
		Layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, itemPadding),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		Padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, not v3 and 12 or 8 + scrollBarThickness),
			PaddingTop = UDim.new(0, 10)
		})
	}

	local children = {
		Corner = createElement("UICorner", {
			CornerRadius = props.CornerRadius or UDim.new(0, 4)
		}),
		Stroke = createElement("UIStroke", {
			Color = props.StrokeColor or Color3.fromRGB(255, 255, 255),
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			Thickness = strokeThickness(props.StrokeThickness or 0.02), -- inferred equivalent call
			Transparency = props.StrokeTransparency or 0.800000012
		})
	}

	if #props.Items == 0 then
		v4.Empty = createElement("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, itemHeight),
			Text = props.EmptyText or "No options",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = math.max(labelTextSize - 4, 10),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = zIndex + 1
		})
	end

	for k, item in props.Items do
		v4[`Item_{item.Id or item.Label or k}`] = dropdownItem(
			item,
			showCheckboxes,
			itemHeight,
			labelTextSize,
			zIndex,
			props.OnItemActivated
		)
	end

	children.Items = createElement("ScrollingFrame", {
		Active = v3,
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		BottomImage = "",
		CanvasSize = UDim2.fromOffset(0, v),
		ClipsDescendants = true,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
		ScrollBarImageTransparency = v3 and 0.15 or 1,
		ScrollBarThickness = not v3 and 0 or scrollBarThickness,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollingEnabled = v3,
		Size = UDim2.fromScale(1, 1),
		TopImage = "",
		ZIndex = zIndex + 1
	}, v4)

	local v5 = {
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		BackgroundColor3 = props.BackgroundColor3 or Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = props.BackgroundTransparency or 0.300000012,
		BorderSizePixel = 0,
		Position = props.Position or UDim2.fromScale(0, 0),
		Size = 0,
		Visible = 0,
		ZIndex = 0
	}
	size = withHeight(size, v2) -- inferred equivalent call
	v5.Size = size
	v5.Visible = props.Visible
	v5.ZIndex = zIndex
	return createElement("Frame", v5, children)
end