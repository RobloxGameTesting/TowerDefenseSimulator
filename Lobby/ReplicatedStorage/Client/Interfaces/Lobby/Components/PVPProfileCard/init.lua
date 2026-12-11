local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PVPCurrentRank = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.PVPProfileCard.PVPCurrentRank)

local PVPPlayerInfo = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.PVPProfileCard.PVPPlayerInfo)

local PVPTitle = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.PVPProfileCard.PVPTitle)
local React = require(ReplicatedStorage.Shared.UI.React)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement
return React.memo(function(props)
	local v = useTransparencyModifier(props.transparency)

	local v2 = {
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = props.position or UDim2.fromScale(0.670046, 0.521967),
		Size = props.size or UDim2.fromScale(0.17, 0.17),
		SizeConstraint = props.sizeConstraint
	}
	local uIAspectRatioConstraint

	if props.aspectRatio then
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectRatio = props.aspectRatio,
			DominantAxis = Enum.DominantAxis.Width,
			AspectType = Enum.AspectType.ScaleWithParentSize
		})
	end

	return createElement("Frame", v2, {
		uIAspectRatioConstraint = uIAspectRatioConstraint,
		content = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.new(),
				BackgroundTransparency = v(0.1),
				Position = UDim2.fromScale(3.37035e-7, 0),
				Size = UDim2.fromScale(1, 1)
			},
			{
				uIStroke = createElement("UIStroke", {
					Color = Color3.new(1, 1, 1),
					Thickness = props.physical and 0 or 3,
					Transparency = v(0.8)
				}),
				uICorner = createElement("UICorner", {
					CornerRadius = UDim.new(props.physical and 0 or 0.0552486, 0)
				}),
				currentRank = createElement(PVPCurrentRank, {
					size = UDim2.fromScale(0.492, 0.724),
					rankName = props.rankName,
					rankIcon = props.rankIcon,
					transparency = props.transparency,
					physical = props.physical
				}),
				playerInfo = createElement(PVPPlayerInfo, {
					size = UDim2.fromScale(0.492, 0.724),
					position = UDim2.fromScale(0.508, 0.276),
					wins = props.wins,
					losses = props.losses,
					enemiesKilled = props.enemiesKilled,
					enemiesSent = props.enemiesSent,
					maxGlobalRank = props.maxGlobalRank,
					globalRank = props.globalRank,
					transparency = props.transparency,
					physical = props.physical
				}),
				title = createElement(PVPTitle, {
					userName = props.userName,
					displayName = props.displayName or props.userName,
					userId = props.userId,
					transparency = props.transparency
				})
			}
		),
		dropShadow = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://18610113607",
			ImageColor3 = Color3.new(),
			ImageTransparency = v(0.8),
			Position = UDim2.fromScale(-0.127281, -0.120995),
			Size = UDim2.fromScale(1.26043, 1.25193),
			ZIndex = -1
		})
	})
end)