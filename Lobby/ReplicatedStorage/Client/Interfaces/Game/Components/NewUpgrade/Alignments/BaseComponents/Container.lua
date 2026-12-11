local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ui.React)

local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local createElement = React.createElement

return function(data)
	local v = useTransparencyModifier(data.Transparency)

	return createElement("Frame", {
		Size = data.Size or UDim2.fromScale(1, 1),
		Position = data.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = data.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = v(data.BackgroundTransparency or 1),
		BackgroundColor3 = data.BackgroundColor3,
		BorderSizePixel = data.BorderSizePixel or 0,
		Active = data.Active,
		Visible = data.Visible,
		ClipsDescendants = data.ClipsDescendants,
		Rotation = data.Rotation,
		ZIndex = data.ZIndex,
		LayoutOrder = data.LayoutOrder,
		AutomaticSize = data.AutomaticSize,
		ref = data.reference,
		[React.Change.AbsoluteSize] = data[React.Change.AbsoluteSize],
		[React.Event.MouseEnter] = data[React.Event.MouseEnter],
		[React.Event.MouseLeave] = data[React.Event.MouseLeave],
		[React.Event.InputBegan] = data[React.Event.InputBegan],
		[React.Event.InputChanged] = data[React.Event.InputChanged],
		[React.Event.InputEnded] = data[React.Event.InputEnded]
	}, {
		children = createElement(React.Fragment, {}, data.children),
		uiScale = data.Scale and createElement("UIScale", { Scale = data.Scale }),
		uiCorner = (data.CornerRadius or data.CornerRadiusScale) and createElement("UICorner", {
			CornerRadius = UDim.new(data.CornerRadiusScale, data.CornerRadius)
		}),
		uiStroke = (data.StrokeColor or data.StrokeThickness or data.StrokeTransparency) and createElement(
			"UIStroke",
			{
				Color = data.StrokeColor,
				Thickness = data.StrokeThickness,
				Transparency = v(data.StrokeTransparency)
			},
			{
				uiGradient = (data.StrokeGradientColor or data.StrokeGradientRotation or data.StrokeGradientTransparency) and createElement("UIGradient", {
					Offset = data.StrokeGradientOffset,
					Color = data.StrokeGradientColor,
					Rotation = data.StrokeGradientRotation,
					Transparency = v(data.StrokeGradientTransparency or NumberSequence.new(0))
				})
			}
		),
		uiGradient = (data.GradientColor or data.GradientRotation or data.GradientTransparency) and createElement("UIGradient", {
			Color = data.GradientColor,
			Rotation = data.GradientRotation,
			Offset = data.GradientOffset,
			Transparency = v(data.GradientTransparency or NumberSequence.new(0))
		}),
		uiAspectRatio = data.AspectRatio and createElement("UIAspectRatioConstraint", {
			AspectRatio = data.AspectRatio
		})
	})
end