local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local Timestamps = require(ReplicatedStorage.Shared.Modules.Timestamps)

local createElement = React.createElement

return function(props)
	return createElement("Frame", {
		Size = props.Size or UDim2.fromScale(0.919, 0),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		AutomaticSize = Enum.AutomaticSize.Y
	}, {
		uiList = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8)
		}),
		text = props.Text and createElement(TextLabel, {
			Size = UDim2.fromScale(1, 0),
			Text = Timestamps.resolve(props.Text, Timestamps.now()),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			TextScaled = false,
			TextTransparency = props.Transparency,
			FontWeight = "SemiBold",
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
			RichText = true
		}, {
			uiPadding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8)
			})
		}),
		holder = not props.Text and createElement("Frame", {
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 1)
		}),
		icon = createElement(ImageLabel, {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 242),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Image = "rbxassetid://" .. props.Image,
			ImageTransparency = props.Transparency,
			LayoutOrder = 0,
			ScaleType = Enum.ScaleType.Crop
		}, {
			uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			dropShadow = createElement(ImageLabel, {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 14, 1, 14),
				Image = "rbxassetid://9239716855",
				ImageTransparency = not props.Transparency and 0.2 or props.Transparency:map(function(p)
					return math.map(p, 0, 1, 0.2, 1)
				end),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(14, 14, 64, 24)
			})
		}),
		divider = createElement("Frame", {
			BackgroundTransparency = not props.Transparency and 0.4 or props.Transparency:map(function(p)
				return math.map(p, 0, 1, 0.4, 1)
			end),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			Size = UDim2.new(1, 0, 0, 1),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2
		}, {
			gradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0),
					NumberSequenceKeypoint.new(0.8, 0),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		})
	})
end