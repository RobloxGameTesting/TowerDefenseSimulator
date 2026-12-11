local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = ReplicatedStorage.Client
local Interfaces = Client.Interfaces

local React = require(ReplicatedStorage.Shared.UI.React)

local Button = require(Interfaces.Universal.Components.Inventory.Button)
local Comma = require(Client.Modules.Comma)
local Icons = require(Interfaces.LegacyInterface.Icons)
local Sift = require(ReplicatedStorage.Packages.Sift)
local TextLabel = require(Interfaces.Components.TextLabel)

local createElement = React.createElement

local v = utf8.char(57346)

local function formatRobuxPrice(robuxPrice) -- 1 equivalent call inferred from this helper
	if type(robuxPrice) == "number" then
		return Comma(robuxPrice)
	end

	if type(robuxPrice) == "string" and robuxPrice ~= "" then
		return robuxPrice
	end

	return "..."
end

local function LockedProductContent(props)
	local v2 = props.onRequirementClick ~= nil
	local robuxPrice = props.robuxPrice ~= nil
	local v3 = v2 or robuxPrice

	local join = Sift.Dictionary.join
	local v4 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = 0,
		ZIndex = 100
	}
	local size

	if v3 then
		size = UDim2.fromScale(0.8, 0.8)
	else
		size = UDim2.fromScale(0.8, 0.5)
	end

	v4.Size = size
	local v5 = join(v4, props.native or {})

	local children = {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0.03, 0)
		}),
		LockIcon = 0,
		LockLabel = 0,
		RequirementButton = 0,
		OrLabel = 0,
		RobuxPrice = 0
	}

	local v6 = {
		BackgroundTransparency = 1,
		Image = Icons.Locked,
		LayoutOrder = 1,
		ScaleType = Enum.ScaleType.Fit,
		Size = 0,
		ZIndex = 100
	}
	local size2

	if v3 then
		size2 = UDim2.fromScale(0.25, 0.25)
	else
		size2 = UDim2.fromScale(0.6, 0.6)
	end

	v6.Size = size2
	children.LockIcon = createElement("ImageLabel", v6, {
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
	})
	local size3

	if v3 then
		size3 = UDim2.fromScale(0.95, 0.25)
	else
		size3 = UDim2.fromScale(0.75, 0.35)
	end

	children.LockLabel = createElement(TextLabel, {
		BackgroundTransparency = 1,
		FontWeight = "Bold",
		LayoutOrder = 2,
		Size = size3,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		StrokeThickness = 0.125,
		Text = props.message or "This product is currently locked.",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextWrapped = true,
		ZIndex = 101
	})

	children.RequirementButton = v2 and createElement(Button, {
		automaticSize = Enum.AutomaticSize.None,
		color = Color3.fromRGB(255, 153, 20),
		dontScale = true,
		icon = Icons.Maps,
		layoutOrder = 3,
		onClick = props.onRequirementClick,
		size = UDim2.fromScale(0.45, 0.17),
		text = "Play",
		textSize = 16,
		zIndex = 101
	})

	children.OrLabel = robuxPrice and createElement(TextLabel, {
		BackgroundTransparency = 1,
		FontWeight = "Bold",
		LayoutOrder = 4,
		Size = UDim2.fromScale(0.95, 0.12),
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		StrokeThickness = 0.125,
		TextTransparency = 0.25,
		Text = "OR",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		ZIndex = 101
	})

	if robuxPrice then
		local v7 = {
			BackgroundTransparency = 1,
			FontWeight = "Bold",
			LayoutOrder = 5,
			Size = UDim2.fromScale(0.8, 0.12),
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			StrokeThickness = 0.125,
			Text = 0,
			TextColor3 = 0,
			TextScaled = true,
			ZIndex = 101
		}

		local v8 = formatRobuxPrice(props.robuxPrice) -- inferred equivalent call
		v7.Text = `{v} {v8}`
		v7.TextColor3 = Color3.fromRGB(255, 255, 255)
		robuxPrice = createElement(TextLabel, v7)
	end

	children.RobuxPrice = robuxPrice
	return createElement("Frame", v5, children)
end

return React.memo(LockedProductContent)