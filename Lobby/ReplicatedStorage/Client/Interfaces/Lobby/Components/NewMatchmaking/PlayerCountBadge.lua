local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abbreviate = require(ReplicatedStorage.Shared.Modules.Abbreviate)
local React = require(ReplicatedStorage.Shared.UI.React)

local MatchmakingStyle = require(script.Parent.MatchmakingStyle)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local createElement = React.createElement
local memo = React.memo

local color = Color3.fromRGB(8, 9, 11)

local function PlayerCountBadge(props)
	local compact = props.compact == true
	local v = math.max(0, (math.floor(props.playerCount)))
	local textSize = useFontScale(MatchmakingStyle.getFontSize("caption", compact))

	local zIndex = props.ZIndex or 2

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = color,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Size = UDim2.fromOffset(compact and 112 or 156, compact and 18 or 28),
		ZIndex = zIndex
	}, {
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.small }),
		DropShadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://9239716855",
			ImageTransparency = MatchmakingStyle.transparency.dropShadow,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 14, 1, 14),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = zIndex - 1
		}),
		Label = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Size = UDim2.fromScale(1, 1),
			Text = `{Abbreviate(v)} Playing`,
			TextColor3 = MatchmakingStyle.colors.text,
			TextScaled = false,
			TextSize = textSize,
			TextWrapped = true,
			ZIndex = zIndex + 1
		}, {
			Padding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, compact and 7 or 10),
				PaddingRight = UDim.new(0, compact and 7 or 10)
			})
		})
	})
end

return memo(PlayerCountBadge)