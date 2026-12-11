local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local PVPProgressBar = require(script.PVPProgressBar)
local RankDisplay = require(script.RankDisplay)

local function PVPUserRank(props)
	local _rankEnum = props.rankEnum
	local rankData = props.rankData
	local previousRankData = props.previousRankData
	local nextRankData = props.nextRankData
	local rank = props.rank
	local emitter = props.emitter

	local createElement = React.createElement
	local v = {
		AnchorPoint = Vector2.new(0, 1),
		Size = UDim2.fromScale(0.325, 0.65),
		Position = props.Position,
		BackgroundTransparency = 1
	}

	local v2 = {
		RankBackgroundImage = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.525),
			Size = UDim2.fromScale(1.65, 1.65),
			BackgroundTransparency = 1,
			Image = "rbxassetid://115188802672020",
			ImageTransparency = 0,
			ZIndex = 1
		}, {
			UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
				AspectRatio = 494 / 655
			})
		}),
		RankGlowImage = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.28),
			Size = UDim2.fromScale(0.85, 0.85),
			BackgroundTransparency = 1,
			Image = "rbxassetid://128192412874734",
			ImageTransparency = 0.3,
			ZIndex = 2
		}),
		RankDisplay = React.createElement(RankDisplay, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(1.05, 1.05),
			Position = UDim2.fromScale(0.5, 0.35),
			HighlightRank = true,
			UserRankText = rankData and rankData.Name or "Unranked",
			RankDescriptionText = "Current Rank",
			Visible = true,
			Icon = rankData and rankData.Icon or "15277395439"
		}),
		BottomFrame = 0
	}

	local createElement2 = React.createElement
	local v3 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.95),
		Size = UDim2.fromScale(1, 0.3),
		BackgroundTransparency = 1
	}
	local progressBar

	if rank:getValue() > 0 then
		progressBar = React.createElement(PVPProgressBar, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 0.775),
			Size = UDim2.fromScale(1, 0.15),
			level = rankData and rankData.Name or "Unranked",
			emitter = emitter == true,
			progress = rank:map(function(p)
				if rankData and p > 0 then
					return p - rankData.RankRange.Min
				end

				return 0
			end),
			maxProgress = rankData and rankData.RankRange.Max - rankData.RankRange.Min or 0
		})
	else
		progressBar = false
	end

	v2.BottomFrame = createElement2("Frame", v3, {
		ProgressBar = progressBar,
		PreviousRank = React.createElement(RankDisplay, {
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromScale(-0.125, -0.5),
			Size = UDim2.fromScale(1.3, 1.3),
			HighlightRank = false,
			UserRankText = previousRankData and previousRankData.Name or "Unranked",
			RankDescriptionText = "Previous Rank",
			Icon = previousRankData and previousRankData.Icon or "15277395439",
			Visible = previousRankData ~= nil
		}),
		NextRank = React.createElement(RankDisplay, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1.125, -0.5),
			Size = UDim2.fromScale(1.3, 1.3),
			HighlightRank = false,
			UserRankText = nextRankData and nextRankData.Name or "Unranked",
			RankDescriptionText = "Next Rank",
			Icon = nextRankData and nextRankData.Icon or "15277395439",
			Visible = nextRankData ~= nil
		}),
		XPGlowImage = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.4),
			Size = UDim2.fromScale(0.6, 1.3),
			BackgroundTransparency = 1,
			Image = "rbxassetid://128192412874734",
			ImageTransparency = 1,
			ZIndex = 1
		}),
		XPLabel = React.createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.4),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.8, 0.175),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold),
			TextScaled = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			ZIndex = 5,
			Text = rank:map(function(p)
				if not rankData or p < 0 then
					return ""
				end

				local v4 = tostring((math.round(p)))
				local max = rankData.RankRange.Max

				if max == 1e999 then
					return `{v4}`
				end

				return `{v4} / {tostring(max)}`
			end)
		}, {
			UIStroke = React.createElement("UIStroke", {
				Thickness = 1,
				Color = Color3.fromRGB(221, 255, 30),
				Transparency = 0.75
			}),
			UIGradient = React.createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 242, 63)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
				}),
				Rotation = -90
			})
		})
	})
	return createElement("Frame", v, v2)
end

return PVPUserRank