local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)

local CompleteOverlay = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Quests.Missions.CompleteOverlay)

local LockOverlay = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Quests.Missions.LockOverlay)

local MissionBanner = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Quests.Missions.MissionBanner)

local MissionObjective = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Quests.Missions.MissionObjective)

local MissionRewards = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Quests.Missions.MissionRewards)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function isButtonHidden(props) -- 4 equivalent calls inferred from this helper
	return props.Locked or props.Completed
end

local function isContractCompleted(props): boolean -- 3 equivalent calls inferred from this helper
	return props.Count == props.Goal and props.CurrentObjectiveIndex == props.NumOfObjectives
end

local function findTowerName(rewards) -- 1 equivalent call inferred from this helper
	for _, item in rewards do
		if item.Type == "tower" then
			return item.Tower
		end
	end

	return "???"
end

return function(props)
	local currentObjectiveIndex = props.CurrentObjectiveIndex or 0

	local v = {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 1
	}

	local v2 = {
		outline = not props.DropShadow and props.Active and createElement("Frame", {
			BackgroundTransparency = 1,
			BorderMode = Enum.BorderMode.Outline,
			Size = UDim2.new(1, 16, 1, 16),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5)
		}, {
			createElement("UICorner", { CornerRadius = UDim.new(0, 18) }),
			createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Thickness = 1,
				LineJoinMode = Enum.LineJoinMode.Round,
				Color = Color3.fromRGB(255, 255, 255)
			})
		}),
		image = props.BackgroundImage and createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = typeof(props.BackgroundImage) == "number" and `rbxassetid://{props.BackgroundImage}` or props.BackgroundImage,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = props.BackgroundImageSize or UDim2.fromScale(1.06, 1.06),
			ZIndex = -1
		}),
		dropShadow = props.DropShadow and createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://9239716855",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = 0.6,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 14, 1, 14),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = -1
		}),
		overlay = 0,
		content = 0,
		children = 0
	}

	local overlay = props.Completed and createElement(CompleteOverlay)

	if not overlay then
		overlay = props.Locked

		if overlay then
			overlay = createElement(LockOverlay, {
				size = UDim2.new(1, 0, 1, 0),
				position = UDim2.new(0, 0, 0, 0),
				towerName = findTowerName(props.Rewards) -- inferred equivalent call
			})
		end
	end

	v2.overlay = overlay

	local v3 = {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = props.BackgroundImage and 1 or props.Gradient and 0 or props.BackgroundTransparency or 0.3,
		BackgroundColor3 = 0,
		BorderMode = 0
	}
	local backgroundColor

	if props.Gradient or props.BackgroundImage then
		backgroundColor = Color3.new(1, 1, 1)
	else
		backgroundColor = props.BackgroundColor3 or Color3.fromRGB(0, 0, 0)
	end

	v3.BackgroundColor3 = backgroundColor

	v3.BorderMode = Enum.BorderMode.Outline
	local v4 = {
		not props.CornerRadius and props.Active and createElement("UICorner", {
			CornerRadius = UDim.new(0, 16)
		}),
		props.CornerRadius and createElement("UICorner", {
			CornerRadius = UDim.new(0, props.CornerRadius)
		}),
		props.Gradient and createElement("UIGradient", {
			Color = props.Gradient,
			Rotation = props.GradientRotation or 90
		}),
		createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		not props.Active and createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			Thickness = 1,
			Color = props.StrokeColor or Color3.fromRGB(162, 162, 162)
		}),
		banner = createElement(MissionBanner, {
			AnchorPoint = Vector2.new(0.5, 0),
			Size = UDim2.new(1, 0, 0, 100),
			Title = props.Title,
			LayoutOrder = 0,
			TimeLeft = props.TimeExpires and props.TimeExpires - workspace:GetServerTimeNow(),
			HeaderColor = props.HeaderColor3,
			TitleColor = props.TitleColor3,
			TitleStroke = props.TitleStroke,
			TitleStrokeThickness = props.TitleStrokeThickness,
			TitlePosition = props.TitlePosition,
			HeaderStroke = props.HeaderStroke,
			HeaderStrokeThickness = props.HeaderStrokeThickness,
			HeaderPosition = props.HeaderPosition,
			HeaderFont = props.HeaderFont,
			HideGradient = props.BackgroundImage ~= nil
		}),
		objective = createElement(MissionObjective, {
			Size = UDim2.new(1, 0, 0, 155),
			Description = props.Description,
			LayoutOrder = 1,
			Count = props.Count,
			Goal = props.Goal,
			CurrentObjectiveNum = currentObjectiveIndex,
			NumOfObjectives = props.NumOfObjectives,
			StrokeColor = props.ObjectiveStrokeColor,
			StrokeThickness = props.ObjectiveStrokeThickness
		}),
		rewards = not props.Active and createElement(MissionRewards, {
			LayoutOrder = 2,
			Rewards = props.Rewards,
			Size = UDim2.new(1, 0, 0, 140),
			StrokeColor = props.RewardStrokeColor,
			StrokeThickness = props.RewardStrokeThickness
		}) or createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 140),
			LayoutOrder = 2
		}),
		nil
	}
	local v5

	if not props.HideAbandon then
		v5 = createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -64, 0, 40),
			LayoutOrder = 3
		}, {
			createElement(
				"Frame",
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					Position = UDim2.fromScale(0.5, 0.4),
					Size = UDim2.new(1, 0, 0, 2)
				},
				{ createElement("UIGradient", {
						Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.5, 0.5),
							NumberSequenceKeypoint.new(1, 1)
						})
					}) }
			)
		})
	end

	v4[6] = v5
	local button = not props.Active and not isButtonHidden(props) and createElement(Button, { -- inferred equivalent call
		LayoutOrder = 4,
		Size = UDim2.fromOffset(150, 46),
		Color = Color3.fromRGB(10, 220, 80),
		Text = Comma(props.Price),
		Icon = "rbxassetid://131637335676840",
		IconScale = 0.75,
		Clicked = function()
			if props.OnStartClicked then
				props.OnStartClicked(props.QuestId, props.Title, props.Price)
			end
		end,
		TextAutomaticSize = Enum.AutomaticSize.X
	})

	if not button then
		local v6

		if props.HideAbandon then
			button = not props.HideAbandon

			if button then
				v6 = isContractCompleted(props) -- inferred equivalent call
				button = v6 and not isButtonHidden(props) and createElement(Button, { -- inferred equivalent call
					LayoutOrder = 4,
					Size = UDim2.fromOffset(208, 46),
					Color = Color3.fromRGB(10, 220, 80),
					Text = "Claim reward",
					IconScale = 0.75,
					Clicked = function()
						if props.OnClaimClicked then
							props.OnClaimClicked(props.QuestGuid)
						end
					end,
					TextAutomaticSize = Enum.AutomaticSize.X
				})
			end
		else
			button = not isContractCompleted(props) and not isButtonHidden(props) and createElement(Button, { -- inferred equivalent call
				LayoutOrder = 4,
				Size = UDim2.fromOffset(208, 46),
				Color = Color3.fromRGB(255, 80, 80),
				TextSize = UDim2.new(1, 0, 0, 24),
				TextScaled = true,
				TextPadding = { Right = UDim.new(0, 16), Left = UDim.new(0, 16) },
				Text = "Abandon Contract",
				TextStrokeTransparency = 0,
				Clicked = function()
					if props.OnAbandonClicked then
						props.OnAbandonClicked(props.QuestGuid, true)
					end
				end
			})

			if not button then
				button = not props.HideAbandon

				if button then
					v6 = isContractCompleted(props) -- inferred equivalent call
					button = v6 and not isButtonHidden(props) and createElement(Button, { -- inferred equivalent call
						LayoutOrder = 4,
						Size = UDim2.fromOffset(208, 46),
						Color = Color3.fromRGB(10, 220, 80),
						Text = "Claim reward",
						IconScale = 0.75,
						Clicked = function()
							if props.OnClaimClicked then
								props.OnClaimClicked(props.QuestGuid)
							end
						end,
						TextAutomaticSize = Enum.AutomaticSize.X
					})
				end
			end
		end
	end

	v4.button = button
	v2.content = createElement("Frame", v3, v4)

	v2.children = createElement(React.Fragment, {}, props.children)
	return createElement("Frame", v, v2)
end