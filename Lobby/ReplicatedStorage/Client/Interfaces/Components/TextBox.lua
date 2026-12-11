local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ui.React)

local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local createElement = React.createElement

local v = { Black = "Heavy", Normal = "Regular" }

return function(props)
	local v2 = useTransparencyModifier(props.Transparency)

	local v3 = {
		["Size"] = props.Size or UDim2.fromScale(1, 1),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = v2(props.BackgroundTransparency or 1),
		BackgroundColor3 = props.BackgroundColor3 or Color3.fromRGB(255, 255, 255),
		BorderSizePixel = props.BorderSizePixel,
		Visible = props.Visible,
		Rotation = props.Rotation,
		ZIndex = props.ZIndex,
		LayoutOrder = props.LayoutOrder,
		AutomaticSize = props.AutomaticSize,
		TextScaled = props.TextScaled ~= false,
		TextWrapped = props.TextWrapped,
		TextTruncate = props.TextTruncate,
		TextSize = props.TextSize,
		TextTransparency = v2(props.TextTransparency),
		Text = props.Text or "",
		TextEditable = props.TextEditable,
		ClearTextOnFocus = props.ClearTextOnFocus,
		Selectable = props.Selectable,
		TextColor3 = props.TextColor3 or Color3.fromRGB(255, 255, 255),
		TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Center,
		TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center,
		PlaceholderText = props.PlaceholderText,
		PlaceholderColor3 = props.PlaceholderColor3 or Color3.fromRGB(255, 255, 255),
		AutoLocalize = props.AutoLocalize,
		RichText = props.RichText,
		FontFace = props.FontWeight and Font.fromName(
			props.Font or "Montserrat",
			Enum.FontWeight[v[props.FontWeight] or props.FontWeight],
			Enum.FontStyle[props.FontStyle or "Normal"]
		) or props.FontFace
	}

	local text = React.Change.Text
	local v4

	if props.OnTextChanged then
		v4 = props.OnTextChanged
	end

	v3[text] = v4
	return createElement("TextBox", v3, {
		children = createElement(React.Fragment, {}, props.children),
		uiCorner = props.CornerRadius and createElement("UICorner", {
			CornerRadius = UDim.new(0, props.CornerRadius)
		}),
		uiStroke = (props.StrokeColor or props.StrokeThickness) and createElement("UIStroke", {
			Color = props.StrokeColor,
			Thickness = props.StrokeThickness,
			Transparency = v2(props.StrokeTransparency),
			ApplyStrokeMode = props.StrokeMode,
			LineJoinMode = props.StrokeLineJoinMode or Enum.LineJoinMode.Bevel
		})
	})
end