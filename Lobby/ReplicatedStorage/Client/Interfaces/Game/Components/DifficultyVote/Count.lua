local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DifficultyStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.DifficultyStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local createElement = React.createElement
local useEffect = React.useEffect

return function(props)
	local backgroundColor, v = useSpring(Color3.fromRGB(0, 255, 127), 1, 40, true)

	local v2 = useCharmSelector(DifficultyStore.getState, function(p)
		return p.selected
	end)

	useEffect(function()
		if v2 == props.DifficultyText then
			v(Color3.fromRGB(53, 53, 53))
		else
			v(Color3.fromRGB(0, 0, 0))
		end
	end, { v2 })

	local function showCrown(): boolean
		local v3 = 0
		local v4 = false

		for k, vote in props.Votes do
			if not (#vote ~= 0 and v3 < #vote) then
				continue
			end

			v3 = #vote
			v4 = k
		end

		return v4 == props.DifficultyText
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = backgroundColor,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(40, 40),
		BackgroundTransparency = 0.5,
		ZIndex = 11
	}, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		uIStroke = createElement("UIStroke", { Thickness = 3, Color = Color3.new(1, 1, 1) }, {
			uIGradient = createElement("UIGradient", {
				Rotation = 45,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, props.GradientColor[1]),
					ColorSequenceKeypoint.new(1, props.GradientColor[2])
				})
			})
		}),
		textLabel = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = props.Votes[props.DifficultyText] and #props.Votes[props.DifficultyText] or "0",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Rotation = 5,
			Size = UDim2.fromScale(0.7, 0.7)
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2 })
		}),
		crown = createElement("ImageLabel", {
			Image = "rbxassetid://16727177152",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(0.5, 4, 0, 0),
			Rotation = 10,
			Size = UDim2.fromOffset(32, 32),
			ZIndex = 0,
			Visible = showCrown()
		})
	})
end