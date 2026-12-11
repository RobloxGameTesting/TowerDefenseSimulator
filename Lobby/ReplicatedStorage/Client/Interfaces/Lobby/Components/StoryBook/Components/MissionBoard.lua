local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local ConsumablePreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.ConsumablePreview)
local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local Icons2 = require(ReplicatedStorage.Shared.Data.Icons)
local NewMaps = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewMaps)

local createElement = React.createElement

local v = {
	Coins = Icons.CoinsTiny,
	Timescale = Icons.Timescale,
	Revive = Icons.Revive,
	Spin = Icons.Spin
}

local function rewardIcon(p) -- 1 equivalent call inferred from this helper
	if p.Type == "Currency" then
		return v[p.Name] or Icons.CoinsTiny
	end

	if p.Type == "Experience" or p.Type == "TowerExp" then
		return Icons.Experience
	end

	if p.Type == "Crate" then
		return Icons2.Crates[p.Name] or ""
	end

	return ""
end

local function createRewardEntry(reward, k: number)
	local v2 = {
		RewardLabel = createElement("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(-0.55, 0.755),
			Size = UDim2.fromScale(2.079, 0.245),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold),
			Text = reward.Name,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextWrapped = true
		}, { UIStroke = createElement("UIStroke", {}) })
	}

	local v3 = {
		BackgroundColor3 = Color3.fromRGB(18, 18, 18),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		LayoutOrder = k,
		Size = UDim2.fromScale(0.119, 0.897)
	}

	local icon = reward.Type == "Consumable"
		and createElement(
			ConsumablePreview,
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.656, 0.656),
				name = reward.Name
			},
			v2
		)

	if not icon then
		icon = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = rewardIcon(reward), -- inferred equivalent call
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(0.656, 0.656)
		}, v2)
	end

	return createElement("Frame", v3, {
		Icon = icon,
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.041, 0) }),
		UIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 2,
			Transparency = 0.8
		})
	})
end

return function(props)
	local v2 = props.map and NewMaps(props.map)
	local image = not (v2 and v2.ImageID) and "rbxassetid://129664072496886" or `rbxassetid://{v2.ImageID}`

	local stars = props.stars or 0
	local children = {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0.04, 0)
		})
	}

	for i = 1, 3 do
		children[`Star_{i}`] = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			LayoutOrder = i,
			Size = UDim2.fromScale(0.3, 1),
			Image = "rbxassetid://17368097932",
			ImageColor3 = i <= stars and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(60, 60, 60),
			ScaleType = Enum.ScaleType.Fit
		}, {
			UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {})
		})
	end

	local canvasSize, v3 = React.useBinding(UDim2.new())

	local rewards = props.rewards
	local v4 = {
		UIPadding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 2),
			PaddingTop = UDim.new(0, 4)
		}),
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 15),
			SortOrder = Enum.SortOrder.LayoutOrder,
			[React.Change.AbsoluteContentSize] = function(p)
				v3(UDim2.fromOffset(p.AbsoluteContentSize.X, 0))
			end
		})
	}

	if rewards then
		for k, reward in rewards do
			v4[`Reward_{k}`] = createRewardEntry(reward, k)
		end
	end

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(9, 9, 9),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.293, 0.018),
		Size = UDim2.fromScale(0.693, 0.793)
	}, {
		Display = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.35),
			Size = UDim2.fromScale(0.976, 0.675)
		}, {
			MissionImage = createElement("ImageLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0, 0.01),
				Size = UDim2.fromScale(0.99, 1.076),
				Image = image,
				ScaleType = Enum.ScaleType.Crop,
				ZIndex = 0
			}),
			MissionTitle = createElement("TextLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.724, 0.1),
				Size = UDim2.fromScale(0.693, 0.141),
				FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				Text = props.missionTitle or "Mission Name",
				TextXAlignment = Enum.TextXAlignment.Left
			}, {
				UIStroke = createElement("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					Thickness = 2
				})
			}),
			ChapterTitle = createElement("TextLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.472, 0.204),
				Size = UDim2.fromScale(0.44, 0.089),
				FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Text = props.chapterTitle or "Chapter Name",
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left
			}, {
				UIStroke = createElement("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					Thickness = 2
				})
			}),
			StarRating = props.stars ~= nil and createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.98, 0.05),
				Size = UDim2.fromScale(0.35, 0.1)
			}, children),
			UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
				AspectRatio = 1.83
			}),
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.034, 0) }),
			UIStroke = createElement("UIStroke", {
				BorderStrokePosition = Enum.BorderStrokePosition.Inner,
				Color = Color3.fromRGB(255, 255, 255),
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Thickness = 0.01,
				Transparency = 0.95
			})
		}),
		Rewards = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.505, 0.88),
			Size = UDim2.fromScale(0.968, 0.262)
		}, {
			RewardsLabel = createElement("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(0.339, 0.25),
				FontFace = Font.fromName("Montserrat", Enum.FontWeight.Heavy),
				Text = "Mission Rewards",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextWrapped = true
			}),
			List = createElement("ScrollingFrame", {
				Active = true,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = canvasSize,
				HorizontalScrollBarInset = Enum.ScrollBarInset.None,
				LayoutOrder = 1,
				Position = UDim2.fromScale(0, 0.328),
				ScrollBarImageTransparency = 1,
				ScrollBarThickness = 0,
				ScrollingDirection = Enum.ScrollingDirection.X,
				Size = UDim2.fromScale(0.994, 0.619)
			}, v4),
			UIListLayout = createElement("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder })
		}),
		Counter = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.fromRGB(39, 39, 39),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(-0.386, 1.076),
				Size = UDim2.fromScale(0.328, 0.073)
			},
			{
				Label = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = 1,
					Size = UDim2.fromScale(0.646, 0.773),
					FontFace = Font.fromName("Montserrat", Enum.FontWeight.SemiBold),
					Text = "Levels completed",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextWrapped = true
				}, {
					UIStroke = createElement("UIStroke", { Thickness = 2 }),
					UITextSizeConstraint = createElement("UITextSizeConstraint", {
						MaxTextSize = 24
					})
				}),
				Count = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = 2,
					Size = UDim2.fromScale(0, 0.55),
					FontFace = Font.fromName("Montserrat", Enum.FontWeight.SemiBold),
					Text = `{props.completedMissions or 0} / {props.totalMissions or 0}`,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextWrapped = false
				}, {
					UIStroke = createElement("UIStroke", { Thickness = 2 }),
					UITextSizeConstraint = createElement("UITextSizeConstraint", {
						MaxTextSize = 24
					})
				}),
				UIListLayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center
				}),
				UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) }),
				InnerStroke = createElement("UIStroke", {
					Color = Color3.fromRGB(109, 109, 109),
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Thickness = 0.05
				})
			}
		),
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.018, 0) }),
		UIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 2,
			Transparency = 0.8
		})
	})
end