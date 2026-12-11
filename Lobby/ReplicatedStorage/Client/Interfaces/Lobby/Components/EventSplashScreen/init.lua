local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)
local Header = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Header)
local React = require(ReplicatedStorage.Shared.UI.React)
local SplashObjectives = require(script.SplashObjectives)
local TopBanner = require(ReplicatedStorage.Client.Interfaces.Universal.Components.TopBanner)

local createElement = React.createElement

local function resolveThumbnail(eventThumbnail) -- 1 equivalent call inferred from this helper
	if type(eventThumbnail) == "string" then
		return eventThumbnail
	end

	return `rbxassetid://{eventThumbnail or 76218218409838}`
end

return function(props)
	local buttons = props.Buttons or {}
	local eventThumbnailPosition = props.EventThumbnailPosition or UDim2.fromScale(0.5, 0.5)

	local children = {}

	for k, button in buttons do
		children[tostring(k)] = createElement(Button, {
			AnchorPoint = button.AnchorPoint,
			Text = button.Text,
			Size = button.Size,
			Position = button.Position,
			Color = button.Color,
			TextFontSize = button.TextFontSize,
			TextScaled = button.TextScaled,
			TextStrokeTransparency = button.TextStrokeTransparency,
			Clicked = button.Clicked
		})
	end

	local v = {
		Visible = props.Visible,
		AnchorPoint = props.AnchorPoint,
		Size = props.Size,
		Position = props.Position,
		BackgroundTransparency = 0.1,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	}

	local constructorValue = createElement("UICorner", { CornerRadius = UDim.new(0, 8) })

	local constructorValue_2 = createElement("UIScale", {
		Scale = props.Scale or 1
	})

	local constructorValue_3 = createElement(TopBanner, {
		Size = UDim2.new(1, 0, 0, 100),
		Title = props.Title,
		SmallTitle = "New Objective",
		RemoveGradient = true,
		BackgroundTransparency = 1
	}, {
		container = createElement(
			"Frame",
			{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true },
			{
				icon = createElement("ImageLabel", {
					Size = UDim2.fromScale(1, 1),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,
					Position = eventThumbnailPosition,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = resolveThumbnail(props.EventThumbnail), -- inferred equivalent call
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 0
				}, {
					uigradient = createElement("UIGradient", {
						Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
						Rotation = -90,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.5),
							NumberSequenceKeypoint.new(0.6, 0.5),
							NumberSequenceKeypoint.new(1, 1)
						})
					})
				})
			}
		)
	})

	local v2 = {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, -100),
		Position = UDim2.new(0.5, 0, 0, 100)
	}
	local v4 = {
		objectiveHeader = createElement(Header, {
			Position = UDim2.fromOffset(56, 20),
			Size = UDim2.new(0.5, 0, 0, 32),
			Title = "Objectives",
			TitleIcon = "rbxassetid://16380994239",
			TextSize = 22
		}),
		objectives = createElement(SplashObjectives, {
			Size = UDim2.new(1, -46, 1, -150),
			Position = UDim2.new(0.5, 0, 0, 50),
			AnchorPoint = Vector2.new(0.5, 0),
			Objectives = props.Objectives
		}),
		startButton = 0,
		buttons = 0
	}
	local startButton

	if not props.Buttons then
		startButton = createElement(Button, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Text = "Affirmative!",
			Size = UDim2.fromOffset(400, 75),
			Position = UDim2.new(0.5, 0, 1, -60),
			Color = Color3.fromRGB(10, 220, 80),
			TextFontSize = 36,
			TextScaled = true,
			TextStrokeTransparency = 0,
			Clicked = props.OnStartClicked
		})
	end

	v4.startButton = startButton
	local buttons2

	if props.Buttons then
		buttons2 = createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.new(1, 0, 0, 75),
				Position = UDim2.new(0.5, 0, 1, -60)
			},
			{
				list = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 16)
				})
			},
			children
		)
	end

	v4.buttons = buttons2
	local v3 = {
		uicorner = constructorValue,
		uiscale = constructorValue_2,
		topbanner = constructorValue_3,
		createElement("Frame", v2, v4)
	}
	return createElement("Frame", v, v3)
end