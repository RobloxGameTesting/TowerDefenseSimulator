local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Party = ReplicatedStorage.Client.Interfaces.Lobby.Components.Party

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local KickButton = require(Party.PlayerParty.KickButton)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement

return function(props)
	local v = React.useContext(PartyContext)

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(7, 7, 7),
		BackgroundTransparency = 0.5,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(379, 78),
		Visible = props.memberUserId ~= nil
	}, {
		kick = v.isHost and createElement(KickButton, {
			kickPlayer = Players:GetPlayerByUserId(props.memberUserId)
		}),
		levelLabel = createElement(TextLabel, {
			FontWeight = "Medium",
			Text = `Lvl. {props.level}`,
			TextScaled = true,
			TextTransparency = 0.3,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(86, 45),
			Size = UDim2.new(0.812, -96, -0.0456, 20),
			AnchorPoint = Vector2.zero
		}),
		playerIcon = createElement(ImageLabel, {
			Image = `rbxthumb://type=AvatarHeadShot&id={props.memberUserId}&w=150&h=150`,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.8,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(64, 64)
		}, {
			uiCorner = createElement("UICorner"),
			uiStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 2,
				Transparency = 0.8
			})
		}),
		playerName = createElement(TextLabel, {
			FontWeight = "Bold",
			Text = props.memberDisplayName,
			TextScaled = true,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(86, 20),
			Size = UDim2.new(0.812, -96, 0, 24),
			AnchorPoint = Vector2.zero,
			StrokeThickness = 3,
			StrokeTransparency = 0.74
		})
	})
end