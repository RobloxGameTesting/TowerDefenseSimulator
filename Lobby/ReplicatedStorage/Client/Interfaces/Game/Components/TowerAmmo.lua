local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(props)
	local maxAmmo = props.MaxAmmo or 100
	local ammo = props.Ammo or 0
	local reloading = props.Reloading or false

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		Position = props.Position or UDim2.new(0.5, 0, 0, -8),
		Size = props.Size or UDim2.new(1, -64, 0, 16),
		Visible = maxAmmo > 0
	}, {
		reloadingBar = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 52, 89),
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 7,
			Visible = reloading
		}, {
			textLabel = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Text = "RELOADING",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 12,
				TextStrokeTransparency = 0,
				TextWrapped = true,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 0.9)
			})
		}),
		bar = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -4, 1, -4)
		}, {
			progress = createElement("Frame", {
				AnchorPoint = Vector2.new(0, 0),
				BackgroundColor3 = Color3.fromRGB(255, 170, 0),
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromScale(math.clamp(ammo / math.max(1, maxAmmo), 0, 1), 1)
			})
		}),
		textLabel = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = props.ammoText or string.format("%d/%d", ammo, maxAmmo),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 12,
			TextStrokeTransparency = 0,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 0, 1, -4),
			ZIndex = 4
		}),
		uIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			LineJoinMode = Enum.LineJoinMode.Bevel
		})
	})
end