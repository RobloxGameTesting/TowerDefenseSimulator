local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Client = ReplicatedStorage.Client

local React = require(Packages.React)

local TextLabel = require(Client.Interfaces.Components.TextLabel)
local Timer = require(Client.Interfaces.Universal.Components.Timer)

local createElement = React.createElement

local function SectionHeader(props)
	local v = { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.7), LayoutOrder = 1 }

	local v2 = {
		Title = createElement(TextLabel, {
			Text = props.title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			FontWeight = "Bold",
			StrokeThickness = 0.125,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		}),
		Timer = 0
	}
	local timer

	if props.timeLeft then
		timer = createElement(Timer, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			TimeLeft = props.timeLeft,
			TimerTemplate = "Refreshes in %s",
			IconScale = 0.65,
			TextSize = 16,
			MaxTextSize = 16,
			CornerRadius = UDim.new(1, 0),
			HasNoStroke = false
		}) or nil
	end

	v2.Timer = timer
	local children = {
		HeaderRow = createElement("Frame", v, v2),
		HorizontalFrame = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.75,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 2),
			LayoutOrder = 3
		})
	}

	return createElement("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		Size = props.size or UDim2.fromScale(0.975, 0.04)
	}, {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0.2, 0)
		})
	}, children)
end

return SectionHeader