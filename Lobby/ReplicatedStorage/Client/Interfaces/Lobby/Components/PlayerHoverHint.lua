local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function toPosition(position: Vector2) -- 1 equivalent call inferred from this helper
	return UDim2.fromOffset(position.X + 10, position.Y)
end

local function PlayerHoverHint(p)
	local position = p.position
	local position2

	if typeof(position) == "Vector2" then
		position2 = toPosition(position) -- inferred equivalent call
	else
		position2 = position:map(toPosition)
	end

	return createElement("Frame", {
		Name = "PlayerHoverHint",
		AnchorPoint = Vector2.new(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(30, 30, 30),
		BackgroundTransparency = 0.2,
		Position = position2,
		Size = UDim2.fromOffset(0, 25),
		Visible = p.visible
	}, {
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		UIStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(193, 193, 193),
			Transparency = 0.5
		}),
		UIPadding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8)
		}),
		Label = createElement("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			Size = UDim2.fromScale(0, 1),
			Text = "\"Click\" to view profile",
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 16
		})
	})
end

return PlayerHoverHint