local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ui.React)

local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local createElement = React.createElement

return function(data)
	local v = useTransparencyModifier(data.Transparency)

	return createElement("ImageLabel", {
		Size = data.Size or UDim2.fromScale(1, 1),
		Position = data.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = data.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = v(data.BackgroundTransparency or 1),
		LayoutOrder = data.LayoutOrder,
		Visible = data.Visible,
		Rotation = data.Rotation,
		ZIndex = data.ZIndex,
		Selectable = data.Selectable,
		Image = data.Image,
		ImageColor3 = data.ImageColor3 or Color3.fromRGB(255, 255, 255),
		ImageTransparency = v(data.ImageTransparency),
		ScaleType = data.ScaleType,
		SliceCenter = data.SliceCenter,
		ImageRectOffset = data.ImageRectOffset,
		ImageRectSize = data.ImageRectSize,
		[React.Event.MouseEnter] = data[React.Event.MouseEnter],
		[React.Event.MouseLeave] = data[React.Event.MouseLeave]
	}, {
		children = createElement(React.Fragment, {}, data.children),
		uiCorner = (data.CornerRadiusScale or data.CornerRadius) and createElement("UICorner", {
			CornerRadius = UDim.new(data.CornerRadiusScale, data.CornerRadius)
		}),
		uiStroke = (data.StrokeColor or data.StrokeThickness) and createElement("UIStroke", {
			Color = data.StrokeColor,
			Thickness = data.StrokeThickness,
			LineJoinMode = Enum.LineJoinMode.Bevel
		}),
		uiGradient = (data.GradientColor or data.GradientRotation or data.GradientTransparency) and createElement("UIGradient", {
			Color = data.GradientColor,
			Rotation = data.GradientRotation,
			Transparency = v(data.GradientTransparency or NumberSequence.new(0))
		}),
		uiAspectRatio = data.AspectRatio and createElement("UIAspectRatioConstraint", {
			AspectRatio = data.AspectRatio
		})
	})
end