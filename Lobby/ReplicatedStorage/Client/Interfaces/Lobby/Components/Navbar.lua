local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useState = React.useState

return function(props)
	local state, setState = useState(Vector2.zero)
	local scale = props.Scale or 1

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.2,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = props.Position,
		Size = props.Size + UDim2.fromOffset(state.X / scale, 0),
		ZIndex = 4
	}, {
		React.createElement(React.Fragment, {}, props.children or {}),
		listLayout = createElement("UIListLayout", {
			Padding = UDim.new(0.05, 0),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			[React.Change.AbsoluteContentSize] = function(p)
				setState(p.AbsoluteContentSize + Vector2.new(12, 0))
			end
		}),
		corner = createElement("UICorner"),
		exitButton = createElement("TextButton", {
			Text = "",
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = 6,
			Size = UDim2.fromScale(0.75, 0.75),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			Selectable = true,
			[React.Event.Activated] = props.OnExitActivated
		}, {
			content = createElement(
				"Frame",
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 60, 60),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1)
				},
				{
					corner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
					stroke = createElement("UIStroke", {
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = Color3.fromRGB(168, 58, 58),
						Thickness = 2
					}),
					icon3 = createElement("ImageLabel", {
						Image = "http://www.roblox.com/asset/?id=9674219565",
						ImageColor3 = Color3.fromRGB(235, 235, 235),
						ScaleType = Enum.ScaleType.Fit,
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(0.545, 0.545),
						SizeConstraint = Enum.SizeConstraint.RelativeYY
					}, {
						aspectRatio = createElement("UIAspectRatioConstraint")
					})
				}
			)
		})
	})
end