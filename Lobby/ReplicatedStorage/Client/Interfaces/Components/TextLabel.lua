local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ui.React)

local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local createElement = React.createElement

local v = { Black = "Heavy", Normal = "Regular" }

return function(data)
	local v2 = useTransparencyModifier(data.Transparency)

	local v3 = {
		Size = data.Size or UDim2.fromScale(1, 1),
		Position = data.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = data.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = v2(data.BackgroundTransparency or 1),
		BackgroundColor3 = data.BackgroundColor3 or Color3.fromRGB(255, 255, 255),
		Visible = data.Visible,
		Rotation = data.Rotation,
		ZIndex = data.ZIndex,
		LayoutOrder = data.LayoutOrder,
		AutomaticSize = data.AutomaticSize,
		TextScaled = data.TextScaled ~= false,
		TextWrapped = data.TextWrapped,
		TextTruncate = data.TextTruncate,
		LineHeight = data.LineHeight,
		TextSize = data.TextSize,
		TextTransparency = v2(data.TextTransparency),
		Text = data.Text or "",
		TextColor3 = data.TextColor3 or Color3.fromRGB(255, 255, 255),
		TextXAlignment = data.TextXAlignment or Enum.TextXAlignment.Center,
		TextYAlignment = data.TextYAlignment or Enum.TextYAlignment.Center,
		AutoLocalize = data.AutoLocalize,
		RichText = data.RichText,
		FontFace = data.FontWeight and Font.fromName(
			data.Font or "Montserrat",
			Enum.FontWeight[v[data.FontWeight] or data.FontWeight],
			Enum.FontStyle[data.FontStyle or "Normal"]
		) or data.FontFace,
		[React.Change.AbsoluteSize] = data[React.Change.AbsoluteSize],
		ref = data.Ref
	}
	local v4 = {
		children = createElement(React.Fragment, {}, data.children),
		uiCorner = data.CornerRadius and createElement("UICorner", {
			CornerRadius = UDim.new(0, data.CornerRadius)
		}),
		uiStroke = 0
	}

	local uiStroke = data.StrokeColor or data.StrokeThickness

	if uiStroke then
		local v5 = {
			Color = data.StrokeColor,
			Thickness = data.StrokeThickness,
			Transparency = v2(data.StrokeTransparency),
			ApplyStrokeMode = data.StrokeMode,
			StrokeSizingMode = data.StrokeSizingMode,
			LineJoinMode = data.StrokeLineJoinMode or Enum.LineJoinMode.Bevel
		}
		local gradient

		if data.StrokeGradientColor then
			gradient = createElement("UIGradient", {
				Color = data.StrokeGradientColor,
				Rotation = data.StrokeGradientRotation or 0
			})
		end

		uiStroke = createElement("UIStroke", v5, { gradient = gradient })
	end

	v4.uiStroke = uiStroke
	return createElement("TextLabel", v3, v4)
end