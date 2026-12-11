local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local useViewportSize = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewportSize)

local createElement = React.createElement

return function(props)
	local mapped = useViewportSize(true):map(function(p)
		return (math.min(1, math.min(p.X, p.Y) / 1157))
	end)

	local v = {
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
		Text = "",
		TextColor3 = Color3.fromRGB(0, 0, 0),
		TextSize = 14,
		AnchorPoint = props.AnchorPoint,
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.2,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Size = UDim2.fromScale(0, 0.9),
		Visible = props.Visible,
		[React.Event.MouseButton1Click] = function()
			Sound("Click"):Play(true)

			if props.clicked then
				props.clicked()
			end
		end
	}
	local v2 = {
		uiSizeConstraint = createElement("UISizeConstraint", { MinSize = Vector2.new(0, 36) }),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		uIPadding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12)
		}),
		Keybind = 0,
		container = 0
	}
	local keybind

	if props.bind then
		keybind = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(18, 18),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 3
		}, {
			corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			text = createElement(TextLabel, {
				Text = props.bind:map(function(value)
					return value or ""
				end),
				TextColor3 = Color3.fromRGB(156, 156, 156),
				TextScaled = true,
				Position = UDim2.fromScale(0, 0),
				AnchorPoint = Vector2.zero,
				Size = UDim2.fromScale(1, 1),
				FontWeight = "Medium",
				Visible = true,
				StrokeThickness = 1,
				StrokeColor = Color3.fromRGB(156, 156, 156)
			})
		})
	end

	v2.Keybind = keybind

	v2.container = createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1
	}, {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 4),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		textLabel = props.text and createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			Text = props.text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 17,
			AnchorPoint = Vector2.new(0, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			LayoutOrder = 1,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(0, 1),
			Visible = mapped:map(function(p): boolean
				return p > 0.65
			end)
		}),
		icon = props.icon and createElement("ImageLabel", {
			Image = typeof(props.icon) == "number" and `rbxassetid://{props.icon}` or props.icon,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(24, 24)
		}),
		children = React.createElement(React.Fragment, {}, props.children or {})
	})
	return createElement("TextButton", v, v2)
end