local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CircularProgressBar = require(ReplicatedStorage.Client.Interfaces.Universal.Components.CircularProgressBar)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)

local createElement = React.createElement

return function(props)
	local v = props.Alpha ~= nil

	local v2 = {
		AnchorPoint = Vector2.new(0, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 24),
		BackgroundColor3 = props.Color,
		LayoutOrder = props.LayoutOrder
	}
	local v3 = {
		gradient = createElement("UIGradient", {
			Rotation = 0,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.25, 0.18),
				NumberSequenceKeypoint.new(0.5, 0.7),
				NumberSequenceKeypoint.new(1, 1)
			})
		}),
		corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		icon = 0,
		alpha = 0,
		amount = 0
	}
	local size

	if v then
		size = UDim2.fromOffset(20, 20)
	else
		size = UDim2.fromOffset(40, 40)
	end

	local v4 = {
		Size = size,
		Position = UDim2.new(0, 10, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = props.Icon,
		ScaleType = Enum.ScaleType.Fit,
		ImageColor3 = 0
	}
	local imageColor

	if props.UseIconColor then
		imageColor = props.Color
	else
		imageColor = Color3.new(1, 1, 1)
	end

	v4.ImageColor3 = imageColor
	v3.icon = createElement("ImageLabel", v4)
	local alpha

	if v then
		alpha = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = 0.4,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 10, 0.5, 0),
			Size = UDim2.fromOffset(28, 28),
			ZIndex = -1
		}, {
			corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			stroke = createElement("UIStroke", { Thickness = 3 }),
			progress = CircularProgressBar({ Alpha = props.Alpha })
		})
	end

	v3.alpha = alpha

	v3.amount = createElement("TextLabel", {
		Size = UDim2.new(1, 0, 0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		Position = UDim2.fromScale(0, 0.5),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Text = props.Value,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.SourceSansBold,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left
	}, {
		padding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 40),
			PaddingRight = UDim.new(0, 10)
		}),
		stroke = createElement("UIStroke", {
			Color = Color3.fromRGB(34, 34, 34),
			LineJoinMode = Enum.LineJoinMode.Round,
			Thickness = 2
		})
	})
	return createElement("Frame", v2, v3)
end