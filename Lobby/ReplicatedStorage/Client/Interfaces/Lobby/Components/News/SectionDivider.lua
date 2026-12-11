local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement

return function(props)
	return createElement("Frame", {
		Size = props.Size or UDim2.fromScale(1, 0),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder
	}, {
		uiList = createElement("UIListLayout", {
			Padding = UDim.new(0, 0),
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		title = createElement(TextLabel, {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 30),
			Text = props.SectionName,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 30,
			TextScaled = false,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextTransparency = props.Transparency,
			LayoutOrder = 0,
			FontWeight = "Bold"
		}),
		bar = createElement("Frame", {
			BackgroundTransparency = props.Transparency or 0,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderColor3 = Color3.fromRGB(84, 84, 84),
			BorderSizePixel = 1,
			Size = UDim2.new(1, -20, 0, 2),
			AnchorPoint = Vector2.new(0.5, 0),
			LayoutOrder = 1
		}),
		content = createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				LayoutOrder = 2,
				AutomaticSize = Enum.AutomaticSize.Y
			},
			{
				content = React.createElement(React.Fragment, {}, props.Content),
				uiList = createElement("UIListLayout", {
					Padding = UDim.new(0, 0),
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Top
				})
			}
		)
	})
end