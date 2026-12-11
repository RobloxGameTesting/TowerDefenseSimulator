local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PVPConstants = require(ReplicatedStorage.Shared.Modules.PVPConstants)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.Data.Seasons.Types)

local PVPItemPreview = require(script.PVPItemPreview)
local PVPLevel = require(script.Parent.PVPLevel)

local createElement = React.createElement

local function convertReward(data)
	if not data or data.type then
		return data
	end

	local kind = data.Type
	local value = data.Value

	local v = { type = kind }

	if kind == "Crate" then
		v.type = "crate"
		v.name = value[1]
		v.amount = value[2] or 1
	elseif kind == "Currency" or kind == "Stat" then
		v.type = "stat"
		v.stat = value[1]
		v.amount = value[2] or 1
	elseif kind == "Tower" then
		v.type = "tower"
		v.name = value[1]
		v.skin = "Default"
	elseif kind == "Skin" then
		v.type = "skin"
		v.tower = value[1]
		v.skin = value[2]
	elseif kind == "Emote" then
		v.type = "emote"
		v.name = value[1]
	elseif kind == "Sticker" then
		v.type = "sticker"
		v.name = value[1]
	elseif kind == "Tag" then
		v.type = "nametag"
		v.name = value[1]
	elseif kind == "Consumable" then
		v.type = "consumable"
		v.name = value[1]
		v.amount = value[2] or 1
	elseif kind == "Totem" then
		v.type = "charm"
		v.name = value[1]
	elseif kind == "Badge" then
		assert(false, "Badge rewards are not supported")
	end

	return v
end

return React.memo(function(props)
	local level = props.level
	local levelIcon = props.levelIcon

	local completed = props.completed
	local selected = props.selected

	if not props.rankRange then
		NumberRange.new(0, 0)
	end

	local v, v2, v3 = unpack(props.rewards or {})
	local color, color2

	if selected then
		color = Color3.fromRGB(254, 163, 3)
		color2 = Color3.fromRGB(255, 255, 255)
	elseif completed then
		color = Color3.fromRGB(42, 255, 97)
		color2 = Color3.fromRGB(11, 33, 0)
	else
		color = Color3.fromRGB(58, 58, 58)
		color2 = Color3.fromRGB(161, 161, 161)
	end

	return createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder or 0,
		Visible = props.Visible
	}, {
		ratio = createElement("UIAspectRatioConstraint", { AspectRatio = 4 }),
		backgroundFrame = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1
		}, {
			dividerFrame = createElement("Frame", {
				Size = UDim2.new(0.85, 0, 0, 2),
				Position = UDim2.fromScale(0.5, 1.45),
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = (props.rankMax == 1e999 or props.rankMax == PVPConstants.RANK_DIFFICULTIES.PVP_midRanks.Min - 1 or props.rankMax == PVPConstants.RANK_DIFFICULTIES.PVP_highRanks.Min - 1) and 1 or 0.95,
				BorderSizePixel = 0
			})
		}),
		contentFrame = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1
		}, {
			uiListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalFlex = "None",
				Padding = UDim.new(0.025, 0)
			}),
			level = createElement(PVPLevel, {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0, 0),
				textPosition = UDim2.fromScale(0.58, 0.5),
				textSize = UDim2.fromScale(0.828, 0.45),
				textXAlignment = Enum.TextXAlignment.Center,
				LayoutOrder = 0,
				level = 1,
				levelIcon = levelIcon,
				color = color,
				textColor = color2,
				Transparency = props.Transparency,
				levelText = level or "Lieutenant III",
				rank = props.rankMin
			}),
			items = createElement("Frame", {
				Size = UDim2.fromScale(0.62, 0.9),
				Position = UDim2.fromScale(1, 0),
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				LayoutOrder = 1
			}, {
				arenaImage = createElement("ImageLabel", {
					Size = UDim2.fromScale(1.1, 1.25),
					Position = UDim2.fromScale(0.5, 0.7),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = props.arenaImage,
					ImageTransparency = 0,
					ZIndex = 0
				}, {
					uiAspectRatio = createElement("UIAspectRatioConstraint", {
						AspectRatio = 256 / 97
					})
				}),
				contentFrame = createElement(
					"Frame",
					{
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.3),
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1
					},
					{
						uiListLayout = createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							SortOrder = Enum.SortOrder.LayoutOrder,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							HorizontalFlex = "None",
							Padding = UDim.new(0.035, 0)
						}),
						uiPadding = createElement("UIPadding", {
							PaddingLeft = UDim.new(0.03, 0),
							PaddingRight = UDim.new(0.03, 0),
							PaddingTop = UDim.new(0.1, 0),
							PaddingBottom = UDim.new(0.1, 0)
						}),
						rewardOne = v and createElement(PVPItemPreview, {
							Size = UDim2.fromScale(1, 1),
							LayoutOrder = 2,
							removeBG = false,
							item = convertReward(v),
							locked = not (completed or selected),
							completed = completed,
							color = color,
							ZIndex = 10,
							AspectRatio = 1
						}),
						rewardTwo = v2 and createElement(PVPItemPreview, {
							Size = UDim2.fromScale(1, 1),
							LayoutOrder = 3,
							Position = UDim2.fromScale(0, 0),
							ZIndex = 10,
							AspectRatio = 1,
							removeBG = false,
							color = color,
							item = convertReward(v2),
							locked = not (completed or selected),
							completed = completed
						}),
						rewardThree = v3 and createElement(PVPItemPreview, {
							Size = UDim2.fromScale(1, 1),
							LayoutOrder = 4,
							Position = UDim2.fromScale(0, 0.5),
							ZIndex = 10,
							AspectRatio = 1,
							color = color,
							removeBG = false,
							item = convertReward(v3),
							locked = not (completed or selected),
							completed = completed
						})
					}
				)
			})
		})
	})
end)