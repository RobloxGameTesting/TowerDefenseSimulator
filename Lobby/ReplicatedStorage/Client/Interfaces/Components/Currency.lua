local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function Currency(props)
	local clickedsByActivated = {
		AnchorPoint = props.anchorPoint or Vector2.new(0, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder or 1,
		Position = props.position or UDim2.fromScale(0, 0.5),
		Selectable = false,
		Size = props.size or UDim2.fromOffset(0, 40),
		ZIndex = props.zIndex or 1,
		Text = "",
		[React.Event.Activated] = props.clicked
	}
	local children = {
		dropShadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://9073106548",
			ImageTransparency = 0.2,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 8, 1, 8),
			SliceCenter = Rect.new(39, 39, 39, 39),
			SliceScale = 1.25,
			ZIndex = -1
		}),
		background = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.new(),
				BackgroundTransparency = 0.4,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 0
			},
			{
				corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
			}
		),
		icon = 0,
		amount = 0,
		button = 0
	}

	local v = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = 0,
		Position = 0,
		Size = 0
	}
	local image

	if props.type then
		image = Icons[props.type]
	end

	v.Image = image
	v.Position = UDim2.fromScale(1, 0.5)
	v.Size = UDim2.fromOffset(56, 56)
	children.icon = createElement(ImageLabel, v)

	local v2 = {
		AnchorPoint = Vector2.new(0, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 50),
		Text = 0,
		TextColor3 = 0,
		TextSize = 30
	}
	local text

	if props.value then
		text = Comma(props.value)
	else
		text = props.value
	end

	v2.Text = text
	v2.TextColor3 = Color3.new(1, 1, 1)
	children.amount = createElement("TextLabel", v2, {
		padding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 26),
			PaddingRight = UDim.new(0, 30)
		}),
		stroke = createElement("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 2,
			Transparency = 0.9
		})
	})
	local button

	if props.clicked then
		button = createElement("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 170, 255),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(30, 30),
			Text = "",
			[React.Event.Activated] = props.clicked
		}, {
			dropShadow = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://9073106548",
				ImageTransparency = 0.2,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.new(1, 8, 1, 8),
				SliceCenter = Rect.new(39, 39, 39, 39),
				SliceScale = 1.25,
				ZIndex = -1
			}),
			icon = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://9230983672",
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(24, 24),
				ZIndex = 2
			}),
			corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
		})
	end

	children.button = button
	return createElement("TextButton", clickedsByActivated, children)
end

return React.memo(Currency)