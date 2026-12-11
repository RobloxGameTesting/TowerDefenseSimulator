local ReplicatedStorage = game:GetService("ReplicatedStorage")

local v = require(ReplicatedStorage.Shared.Modules.PlaytimeRewardData)
local React = require(ReplicatedStorage.Shared.UI.React)

local CloseButton = require(script.CloseButton)
local Holder = require(script.Holder)
local PlaytimeRewardButton = require(script.PlaytimeRewardButton)
local TextLabel = require(script.TextLabel)
local VideoFrame = require(script.VideoFrame)

local memo = React.memo

local function PlaytimeRewards(props)
	local v2 = math.floor(props.timeUntilVideoReset / 3600)
	local v3 = math.floor(props.timeUntilVideoReset / 60) % 60
	local v4 = props.timeUntilVideoReset % 60

	local text = React.useMemo(function()
		if v2 == 0 then
			return string.format("%d:%02d", v3, v4)
		end

		return string.format("%d:%02d:%02d", v2, v3, v4)
	end, { v2, v3, v4 })

	local total = 0

	local children = {
		UIGridLayout = React.createElement("UIGridLayout", {
			CellPadding = UDim2.fromScale(0, 0.05),
			CellSize = UDim2.fromScale(0.3, 0.47),
			FillDirectionMaxCells = 3,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		})
	}

	if not v then
		v = {
			{ seconds = 300, reward = "Low Tier Chest", amount = 1 },
			{ seconds = 900, reward = "Low Tier Chest", amount = 2 },
			{ seconds = 1800, reward = "Mid Tier Chest", amount = 1 },
			{ seconds = 3600, reward = "Mid Tier Chest", amount = 2 },
			{ seconds = 7200, reward = "High Tier Chest", amount = 1 },
			{ seconds = 14400, reward = "High Tier Chest", amount = 2 }
		}
	end

	for k, v5 in v do
		local claimed = props.claimed[k] or false

		children[`RewardButton_{k}`] = React.createElement(PlaytimeRewardButton, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			playtime = props.playtime,
			playtimeRequirement = v5.seconds,
			claimed = claimed,
			LayoutOrder = k,
			crateName = v5.reward,
			quantity = v5.amount,
			onClick = props.onClaimed,
			onInfoClicked = props.onRewardInfoSelected
		})

		total += claimed and 1 or 0
	end

	local rewardInfo

	if props.rewardInfo ~= nil then
		local children2 = {}

		for k, text2 in props.rewardInfo do
			children2[`Info_{k}`] = React.createElement(TextLabel, {
				AutomaticSize = Enum.AutomaticSize.XY,
				Size = UDim2.fromScale(1, 0.08),
				BackgroundTransparency = 1,
				Text = text2,
				LayoutOrder = k + 1,
				FontWeight = Enum.FontWeight.Medium
			}, {
				UITextSizeConstraint = React.createElement("UITextSizeConstraint", {
					MaxTextSize = 18
				}),
				UIStroke = React.createElement("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
					Thickness = 1
				})
			})
		end

		rewardInfo = React.createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(-0.02, 0.02),
			Size = UDim2.fromScale(0.45, 0.65),
			BackgroundTransparency = 0.4,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0.03, 0),
				PaddingLeft = UDim.new(0.03, 0),
				PaddingRight = UDim.new(0.03, 0)
			}),
			UIStroke = React.createElement(
				"UIStroke",
				{
					Color = Color3.fromRGB(255, 255, 255),
					ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
					LineJoinMode = Enum.LineJoinMode.Round,
					Thickness = 1
				},
				{
					UIGradient = React.createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(45, 45, 45))
						}),
						Rotation = 50
					})
				}
			),
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			UIListLayout = React.createElement("UIListLayout", {
				Padding = UDim.new(0, 0),
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top
			}),
			Title = React.createElement(TextLabel, {
				Size = UDim2.fromScale(0.8, 0.07),
				BackgroundTransparency = 1,
				Text = "Reward Info",
				LayoutOrder = 0
			}),
			Separator = React.createElement("Frame", {
				Size = UDim2.fromScale(0.9, 0.005),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0.6,
				BorderSizePixel = 0,
				LayoutOrder = 1
			}, {
				UIGradient = React.createElement("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.25, 0),
						NumberSequenceKeypoint.new(0.75, 0),
						NumberSequenceKeypoint.new(1, 1)
					})
				}),
				UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 4) })
			}),
			React.createElement(React.Fragment, {}, children2)
		})
	end

	return React.createElement("Frame", {
		Visible = true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.4, 0.55),
		BackgroundTransparency = 0.3
	}, {
		AspectRatio = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = 0.8,
			DominantAxis = Enum.DominantAxis.Height,
			AspectType = Enum.AspectType.ScaleWithParentSize
		}),
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		UIStroke = React.createElement(
			"UIStroke",
			{
				Color = Color3.fromRGB(255, 255, 255),
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				LineJoinMode = Enum.LineJoinMode.Round,
				Thickness = 1
			},
			{
				UIGradient = React.createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(45, 45, 45))
					}),
					Rotation = 90
				})
			}
		),
		UIGradient = React.createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(66, 66, 66)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
			}),
			Rotation = 65
		}),
		CloseButton = React.createElement(CloseButton, {
			title = "Close",
			visible = true,
			onClick = props.onClose
		}),
		TitleFrame = React.createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 0.14),
				Position = UDim2.fromScale(0, 0.015)
			},
			{
				Frame = React.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.fromScale(0.911, 0.022),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.6,
					BorderSizePixel = 0
				}, {
					UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 6) })
				}),
				Desc = React.createElement(TextLabel, {
					AnchorPoint = Vector2.new(0.5, 0),
					Text = "Earn rewards for playing!",
					Position = UDim2.fromScale(0.5, 0.6),
					Size = UDim2.fromScale(0.925, 0.259),
					TextXAlignment = Enum.TextXAlignment.Left
				}),
				Title = React.createElement(TextLabel, {
					AnchorPoint = Vector2.new(0.5, 0),
					Text = "Free Rewards!",
					Position = UDim2.fromScale(0.5, 0.088),
					Size = UDim2.fromScale(0.925, 0.443),
					TextXAlignment = Enum.TextXAlignment.Left,
					FontWeight = Enum.FontWeight.ExtraBold
				})
			}
		),
		Items = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, props.canSeeAds and 0.19 or 0.25),
			Size = UDim2.fromScale(1, 0.62)
		}, children),
		AdditionalRewards = props.canSeeAds and React.createElement(
			Holder,
			{
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 0.981),
				Size = UDim2.fromScale(0.956, 0.152),
				BackgroundTransparency = 0.2
			},
			{
				Title = React.createElement(TextLabel, {
					AnchorPoint = Vector2.new(0.5, 0),
					Text = "Extra Rewards!",
					Position = UDim2.fromScale(0.194, 0.237),
					Size = UDim2.fromScale(0.307, 0.259),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextScaled = true,
					FontWeight = Enum.FontWeight.SemiBold
				}),
				Desc = React.createElement(TextLabel, {
					AnchorPoint = Vector2.new(0.5, 0),
					Text = "Resets in",
					Position = UDim2.fromScale(0.113, 0.536),
					Size = UDim2.fromScale(0.147, 0.233),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextScaled = true
				}),
				Timer = React.createElement(TextLabel, {
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundColor3 = Color3.fromRGB(124, 124, 124),
					Text = text,
					Position = UDim2.fromScale(0.274, 0.536),
					Size = UDim2.fromScale(0.147, 0.233),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextScaled = true,
					FontWeight = Enum.FontWeight.SemiBold
				}, {
					UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
					UIPadding = React.createElement("UIPadding", {
						PaddingLeft = UDim.new(0.1, 0),
						PaddingRight = UDim.new(0.1, 0)
					}),
					UITextSizeConstraint = React.createElement("UITextSizeConstraint", {
						MinTextSize = 10,
						MaxTextSize = 15
					})
				}),
				VideoFrames = React.createElement(VideoFrame, {
					AnchorPoint = Vector2.new(0, 0),
					Position = UDim2.fromScale(0.374, 0.083),
					Size = UDim2.fromScale(0.597, 0.852),
					videoStates = props.videoStates,
					onVideoClaimed = props.onVideoClaimed
				})
			}
		),
		rewardInfo = rewardInfo
	})
end

return memo(PlaytimeRewards)