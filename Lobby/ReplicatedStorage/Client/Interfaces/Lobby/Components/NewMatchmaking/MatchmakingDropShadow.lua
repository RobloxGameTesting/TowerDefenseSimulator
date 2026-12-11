local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)

local createElement = React.createElement

local function MatchmakingDropShadow(p)
	local overscan = p.overscan or 14

	return createElement(ImageLabel, {
		Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://9239716855",
		ImageTransparency = MatchmakingStyle.transparency.dropShadow,
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Slice,
		Size = UDim2.new(1, overscan, 1, overscan),
		SliceCenter = Rect.new(14, 14, 64, 24),
		ZIndex = p.zIndex or 0,
		disableSpinner = true
	})
end

return React.memo(MatchmakingDropShadow)