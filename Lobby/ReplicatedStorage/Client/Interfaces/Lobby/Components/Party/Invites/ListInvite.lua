local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Party = ReplicatedStorage.Client.Interfaces.Lobby.Components.Party

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local ListInviteButton = require(Party.Invites.ListInviteButton)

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
		Size = UDim2.new(1, -20, 0, 80)
	}, {
		nameLabel = createElement(TextLabel, {
			FontWeight = "Heavy",
			Text = props.displayName,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 24,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromScale(0.206, 0.254),
			Size = UDim2.new(0.433, 0, -0.0889, 32),
			StrokeThickness = 3,
			StrokeTransparency = 0.7,
			AnchorPoint = Vector2.zero
		}),
		uiGradient = createElement("UIGradient"),
		buttons = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(0.969, -120, 0.5, 0),
			Size = UDim2.fromOffset(160, 48)
		}, {
			accept = createElement(ListInviteButton, {
				imageColor3 = Color3.fromRGB(58, 222, 64),
				image = "rbxassetid://17275148743",
				layoutOrder = 1,
				onClick = function()
					v.acceptInvite(props.player)
				end
			}),
			deny = createElement(ListInviteButton, {
				imageColor3 = Color3.fromRGB(247, 63, 66),
				text = "X",
				layoutOrder = 2,
				onClick = function()
					v.denyInvite(props.player)
				end
			}),
			uiListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 4),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			})
		}),
		levelLabel = createElement(TextLabel, {
			Text = "Lvl " .. props.level,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 16,
			TextTransparency = 0.41,
			TextXAlignment = Enum.TextXAlignment.Left,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.412, 0.637),
			Size = UDim2.fromOffset(263, 15),
			StrokeThickness = 2,
			StrokeTransparency = 1
		}),
		player = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.65,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.139, 0.5),
			Size = UDim2.fromOffset(60, 60)
		}, {
			uiCorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			icon = createElement(ImageLabel, {
				Image = `rbxthumb://type=AvatarHeadShot&id={props.userId}&w=150&h=150`,
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2
			}, {
				uICorner1 = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
			}),
			uiStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(36, 36, 36),
				Thickness = 4,
				Transparency = 0.8
			})
		}),
		playerShadow = createElement(ImageLabel, {
			Image = "rbxassetid://16691356182",
			ImageColor3 = Color3.fromRGB(147, 185, 255),
			ImageTransparency = 0.85,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.139, 0.5),
			Size = UDim2.fromOffset(100, 100),
			ZIndex = -1
		})
	})
end