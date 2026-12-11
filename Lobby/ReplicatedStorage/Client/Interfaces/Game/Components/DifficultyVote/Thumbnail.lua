local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DifficultyVote = ReplicatedStorage.Client.Interfaces.Game.Components.DifficultyVote
local PlayerIcon = require(DifficultyVote.PlayerIcon)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local Event = React.Event
local useEffect = React.useEffect
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local children = {}

local function createPlayerIcons(difficultyText: string)
	for _, v in Players:GetPlayers() do
		children[v.UserId] = createElement(PlayerIcon, {
			PlayerId = v.UserId,
			DifficultyName = difficultyText
		})
	end

	return children
end

return function(props)
	local scale, v = useSpring(1, 0.6, 5, true)

	useEffect(function()
		if props.Locked then
			v(1.2)
		else
			v(1)
		end
	end, { props.Locked })
	local groupColor

	if props.Locked then
		groupColor = Color3.fromRGB(22, 22, 22)
	else
		groupColor = Color3.fromRGB(255, 255, 255)
	end

	return createElement("CanvasGroup", {
		GroupColor3 = groupColor,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1)
	}, {
		uICorner = createElement("UICorner"),
		image = createElement("ImageLabel", {
			Image = props.Image,
			ScaleType = Enum.ScaleType.Crop,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Rotation = imageRotation,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0,
			[Event.MouseEnter] = function()
				v(1.2)
			end,
			[Event.MouseLeave] = function()
				v(1)
			end
		}, {
			uiScale = createElement("UIScale", { Scale = scale })
		}),
		players = React.createElement(React.Fragment, {}, createPlayerIcons(props.DifficultyText))
	})
end