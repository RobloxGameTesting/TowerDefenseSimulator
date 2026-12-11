local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function RewardVictoryBanner(props)
	local colorSequence = props.won
		and ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 238, 0)),
			ColorSequenceKeypoint.new(0.508651, Color3.fromRGB(255, 210, 28)),
			ColorSequenceKeypoint.new(0.513841, Color3.fromRGB(255, 192, 32)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 115, 0))
		})
		or ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 29, 70)),
			ColorSequenceKeypoint.new(0.50346, Color3.fromRGB(255, 63, 31)),
			ColorSequenceKeypoint.new(0.512111, Color3.fromRGB(255, 66, 28)),
			ColorSequenceKeypoint.new(0.598616, Color3.fromRGB(255, 114, 33)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 41, 41))
		})

	local color = props.won and Color3.fromRGB(255, 41, 45) or Color3.new(0, 0, 0)

	local text = props.won and "TRIUMPH!" or "YOU LOST"

	if props.isPVP then
		text = Enum2.Team.ToString(props.team):upper() .. " WINS!"

		if props.team == Enum2.Team.Blue then
			color = Color3.fromRGB(0, 170, 255)
		elseif props.team == Enum2.Team.Red then
			color = Color3.fromRGB(255, 0, 0)
		end
	end

	return createElement("ImageLabel", {
		BackgroundTransparency = 1,
		Image = "rbxassetid://127765224114156",
		ImageColor3 = color,
		Position = UDim2.fromScale(-0.0849979, -0.117544),
		Size = UDim2.fromScale(1.16935, 0.252632)
	}, {
		textLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum2.FontWeight.Heavy,
				Enum2.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.5, 0.39),
			Size = UDim2.fromScale(0.624521, 0.7),
			Text = text,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true
		}, {
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				Thickness = 5,
				Transparency = 0.35
			}),
			uIGradient = createElement("UIGradient", { Color = colorSequence, Rotation = 90 })
		})
	})
end

return React.memo(RewardVictoryBanner)