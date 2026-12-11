local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)

local useMediaQuery = require(Hooks.useMediaQuery)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local useBinding = React.useBinding
local createElement = React.createElement
return (React.memo(function(props)
	local title = props.title
	local subTitle = props.subTitle
	local render = props.render

	local transparency = props.Transparency or useBinding(0)
	local v = useTransparencyModifier(transparency)

	local v2 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = props.BackgroundColor3 or Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = 0,
		Position = 0,
		Visible = 0
	}
	local size

	if props.size then
		size = props.size
	else
		size = useMediaQuery("large", true):map(function(p)
			return p and UDim2.fromScale(0.475, 0.574) or UDim2.fromScale(0.4, 0.4)
		end)
	end

	v2.Size = size

	v2.Position = props.Position or UDim2.fromScale(0.5, 0.5)
	v2.Visible = props.Visible
	local children = {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectRatio = props.AspectRatio or 1.65
		}),
		sizeConstraint = 0,
		content = 0,
		bG = 0,
		bGRender = 0,
		title = 0,
		subTitle = 0,
		icon = 0
	}
	local sizeConstraint

	if not props.disableSizeConstraint then
		sizeConstraint = createElement("UISizeConstraint", {
			MaxSize = Vector2.new(props.MaxSize or 900, 1e999)
		})
	end

	children.sizeConstraint = sizeConstraint

	children.content = createElement(
		"Frame",
		{
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ClipsDescendants = props.ClipsDescendants,
			ZIndex = 4
		},
		nil,
		props.children or {}
	)

	children.bG = createElement(ImageLabel, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Image = "rbxassetid://93677620891960",
		ImageTransparency = transparency,
		Position = UDim2.fromScale(0.5, 0.509),
		Size = UDim2.fromScale(1.13, 1.21),
		disableSpinner = true,
		ZIndex = 1
	})

	children.bGRender = createElement(ImageLabel, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Image = `rbxassetid://{render or 15695044073}`,
		ImageTransparency = v(props.renderTransparency or 0.8),
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Crop,
		Size = UDim2.fromScale(1, 0.996),
		ZIndex = 2
	}, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.0217, 0) })
	})
	local title2

	if title then
		title2 = createElement("TextLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Position = props.titlePosition or UDim2.fromScale(0.035, 0.03),
			Size = props.titleSize or UDim2.fromScale(0.622, 0.111),
			Text = title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextTransparency = transparency,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 3
		}) or nil
	end

	children.title = title2
	local subTitle2

	if subTitle then
		subTitle2 = createElement("TextLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = props.subTitlePosition or UDim2.fromScale(0.0734, 0.162),
			Size = props.subTitleSize or UDim2.fromScale(0.452, 0.0664),
			Text = subTitle,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextTransparency = v(0.4),
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 3
		}) or nil
	end

	children.subTitle = subTitle2
	local icon

	if subTitle and not props.disableIcon then
		icon = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://82991540492128",
			ImageTransparency = transparency,
			Position = props.iconPosition or UDim2.fromScale(0.0354, 0.196),
			Size = props.iconSize or UDim2.fromScale(0.0282, 0.0475),
			ScaleType = Enum.ScaleType.Fit,
			disableSpinner = true,
			ZIndex = 3
		}) or nil
	end

	children.icon = icon
	return createElement("Frame", v2, children)
end))