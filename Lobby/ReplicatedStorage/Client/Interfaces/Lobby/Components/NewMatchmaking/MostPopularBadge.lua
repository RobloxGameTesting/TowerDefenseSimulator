local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local MatchmakingModel = require(script.Parent.MatchmakingModel)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)
local ServerCountStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.ServerCountStore)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local createElement = React.createElement
local memo = React.memo

local color = Color3.fromRGB(44, 232, 81)
local color2 = Color3.fromRGB(32, 171, 55)

local function MostPopularBadge(props)
	local compact = props.compact == true
	local mostPopularCategory = props.mostPopularCategory
	local v = useCharmSelector(ServerCountStore.getState, function(p)
		if mostPopularCategory then
			return mostPopularCategory
		end

		return MatchmakingModel.getMostPopularCategory(p.serverCount)
	end, { mostPopularCategory })
	local textSize = useFontScale(MatchmakingStyle.getFontSize("caption", compact))

	if v ~= props.category then
		return nil
	end

	local v2 = compact and 108 or 168
	local v3 = v2 / 6
	local zIndex = props.ZIndex or 2

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Size = UDim2.fromOffset(v2, v3),
		ZIndex = zIndex
	}, {
		AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 6 }),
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
		Icon = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://16381447184",
			Position = UDim2.fromScale(0.1, 0.5),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(0.2, 0.6),
			ZIndex = zIndex + 1
		}, {
			AspectRatio = createElement("UIAspectRatioConstraint")
		}),
		Label = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.2, 0),
			Size = UDim2.fromScale(0.8, 1),
			Text = "Most Popular!",
			TextColor3 = MatchmakingStyle.colors.text,
			TextScaled = false,
			TextSize = textSize,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = zIndex + 1
		}, {
			Padding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0.1, 0),
				PaddingLeft = UDim.new(0.05, 0),
				PaddingRight = UDim.new(0.1, 0),
				PaddingTop = UDim.new(0.1, 0)
			}),
			Stroke = createElement("UIStroke", {
				Color = color2,
				Thickness = MatchmakingStyle.strokeThickness.thick
			})
		})
	})
end

return memo(MostPopularBadge)