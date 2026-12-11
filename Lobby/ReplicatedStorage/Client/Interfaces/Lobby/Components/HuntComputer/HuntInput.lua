local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextBox = require(ReplicatedStorage.Client.Interfaces.Components.TextBox)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local createElement = React.createElement
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useBinding = React.useBinding
local useEffect = React.useEffect
local Tween = ReactFlow.Tween
local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation

local Components = ReplicatedStorage.Client.Interfaces.Components

local BattlepassButton = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass.BattlepassButton)
local IconButton = require(Components.IconButton)

local random = Random.new()

local function computerTextBox(props)
	return createElement(TextBox, {
		Font = "RobotoMono",
		FontWeight = "Bold",
		PlaceholderColor3 = props.textColor,
		PlaceholderText = "[ ENTER CODE ]",
		Text = props.text,
		TextTransparency = props.transparency,
		TextColor3 = props.textColor,
		TextScaled = true,
		Position = props.position,
		Size = UDim2.fromScale(0.25, 0.0375),
		StrokeColor = Color3.fromRGB(14, 40, 13),
		StrokeTransparency = props.transparency,
		OnTextChanged = function(p)
			if props.onTextChanged then
				props.onTextChanged(p.Text)
			end
		end
	})
end

local function questCompletePrompt(props)
	return createElement(
		"Frame",
		{
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = props.position,
			BackgroundTransparency = 1
		},
		{
			text = createElement(TextLabel, {
				Size = UDim2.fromScale(0.35, 0.09),
				Position = UDim2.fromScale(0.5, 0.4),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				TextScaled = true,
				Text = `[ {props.text} ]`,
				TextColor3 = Color3.fromRGB(35, 252, 31),
				TextTransparency = props.transparency,
				StrokeColor = Color3.fromRGB(14, 40, 13),
				StrokeTransparency = props.transparency
			}),
			checkmark = createElement("ImageLabel", {
				Size = UDim2.fromScale(0.1, 0.1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://12289762618",
				ImageTransparency = props.transparency
			}, {
				aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
			})
		}
	)
end

return function(props)
	local v, _, v2 = useSpring(0, 0.15, 100, true)
	local v3, _, v4 = useSpring(0, 1, 12, true)

	local v5 = useSound("Correct Code")
	local v6 = useSound("Incorrect Code")
	local v7 = useSound("Boot Super Computer")
	local v8 = {
		useSound("Keystroke" .. 1),
		useSound("Keystroke" .. 2),
		useSound("Keystroke" .. 3),
		useSound("Keystroke" .. 4),
		useSound("Keystroke" .. 5),
		useSound("Keystroke" .. 6),
		(useSound("Keystroke" .. 7))
	}

	local text, v9 = useBinding("")

	local v10, v11 = useGroupAnimation({
		enable = useAnimation({
			transparency = Tween({ target = 0, info = TweenInfo.new(0.1) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.5), info = TweenInfo.new(0.2) })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = TweenInfo.new(0.1) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.8), info = TweenInfo.new(0.2) })
		})
	}, { transparency = 1, position = UDim2.fromScale(0.5, 0.6) })

	local v12, v13 = useGroupAnimation({
		enable = useAnimation({
			transparency = Tween({ target = 0, info = TweenInfo.new(0.1) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.5), info = TweenInfo.new(0.2) })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = TweenInfo.new(0.1) })
		})
	}, { transparency = 1, position = UDim2.fromScale(0.5, 0.8) })

	useEffect(function()
		if props.uiVisible then
			v7()
		end

		v9("")
		v11(props.uiVisible and "enable" or "disable")
		v13(props.complete and props.uiVisible and "enable" or "disable")
	end, { props.uiVisible, props.complete })

	return createElement(
		"Frame",
		{
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = v10.position,
			BackgroundTransparency = 1
		},
		{
			closeButton = createElement(IconButton, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
				Position = UDim2.new(0.7, -35, 0.165, 35),
				Size = UDim2.fromOffset(30, 30),
				Color = Color3.fromRGB(255, 60, 60),
				Transparency = v10.transparency,
				Clicked = props.closed
			}),
			input = not props.complete and createElement(computerTextBox, {
				text = text,
				transparency = v10.transparency,
				position = v:map(function(p)
					local v14 = math.floor(p * 100) / 100
					return UDim2.fromScale(0.5 + v14 / 2000, 0.375)
				end),
				textColor = v3:map(function(value)
					return Color3.fromRGB(35, 252, 31):Lerp(Color3.fromRGB(255, 0, 0), (math.clamp(value, 0, 1)))
				end),
				onTextChanged = function(p: string)
					v9(p)
					v8[random:NextInteger(1, 7)]()
				end
			}),
			completeImage = props.complete and createElement(questCompletePrompt, {
				position = v12.position,
				transparency = v12.transparency,
				text = props.successText
			}),
			sendButton = not props.complete and createElement(BattlepassButton, {
				Size = UDim2.fromScale(0.25, 0.075),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.675),
				text = "SEND",
				transparency = v10.transparency,
				clicked = function()
					local value = text:getValue()

					if value ~= "" and props.entered(value) then
						v5()
					else
						v2(250)
						v4(10)
						v6()
					end

					v9("")
				end
			}),
			background = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Image = "rbxassetid://139735184273975",
				ImageTransparency = v10.transparency,
				Size = UDim2.fromScale(0.5, 0.8),
				ZIndex = -1,
				Position = UDim2.fromScale(0.5, 0.5)
			}),
			aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1.5 }),
			sizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(1200, 1600) })
		}
	)
end