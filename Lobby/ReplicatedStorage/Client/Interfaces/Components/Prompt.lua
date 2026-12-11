local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

return function(props)
	local v = useScale(1)

	local v2 = {
		Visible = props.Visible,
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		Size = props.Size or UDim2.fromOffset(0, 80 * v),
		ZIndex = 2
	}

	local v3 = {
		background = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(36, 36, 36),
			BackgroundTransparency = 0.05,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0
		}, { uICorner = createElement("UICorner") }),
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
		}),
		content = 0
	}

	local v4 = {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(0, 1)
	}
	local v5 = {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 16 * v),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		uIPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 8 * v),
			PaddingLeft = UDim.new(0, 8 * v),
			PaddingRight = UDim.new(0, 8 * v),
			PaddingTop = UDim.new(0, 8 * v)
		}),
		icon = 0,
		title = 0,
		description = 0,
		buttons = 0
	}
	local icon

	if props.Icon then
		icon = createElement("ImageLabel", {
			Image = "rbxassetid://" .. props.Icon,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0, 32 * v),
			Size = UDim2.fromOffset(64 * v, 64 * v)
		}, { uIPadding1 = createElement("UIPadding") }) or nil
	end

	v5.icon = icon
	local title

	if props.Title then
		title = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			RichText = true,
			Text = props.Title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = math.floor(34 * v),
			AnchorPoint = Vector2.new(0.5, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Position = UDim2.new(0.5, 0, 0, 114 * v),
			Size = UDim2.fromOffset(0, 20 * v)
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 3, Transparency = 0.8 }),
			uIPadding3 = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 16 * v),
				PaddingLeft = UDim.new(0, 8 * v),
				PaddingRight = UDim.new(0, 8 * v),
				PaddingTop = UDim.new(0, 16 * v)
			})
		}) or nil
	end

	v5.title = title
	local description

	if props.Description then
		description = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.SemiBold,
				Enum.FontStyle.Normal
			),
			RichText = true,
			Text = props.Description,
			TextColor3 = Color3.fromRGB(163, 163, 163),
			TextSize = math.floor(20 * v),
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Position = UDim2.new(0.5, 0, 0, 144 * v),
			Size = UDim2.fromOffset(280 * v, 0)
		}) or nil
	end

	v5.description = description

	v5.buttons = createElement(
		"Frame",
		{
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = 4
		},
		{
			uIListLayout1 = createElement("UIListLayout", {
				Padding = UDim.new(0, 8 * v),
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			uIPadding2 = createElement("UIPadding", {
				PaddingTop = UDim.new(0, 8 * v),
				PaddingBottom = UDim.new(0, 16 * v)
			}),
			content = React.createElement(React.Fragment, {}, props.children or {})
		}
	)
	v3.content = createElement("Frame", v4, v5)
	return createElement("Frame", v2, v3)
end