local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Inventory.Button)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local RarityColors = require(ReplicatedStorage.Shared.Modules.RarityColors)
local React = require(ReplicatedStorage.Shared.UI.React)
local TextMarquee = require(ReplicatedStorage.Client.Interfaces.Universal.Components.TextMarquee)
local useTowerData = require(ReplicatedStorage.Client.Interfaces.Hooks.useTowerData)

local createElement = React.createElement
local memo = React.memo

local v = {
	[Enum2.TowerCategory.Starter] = Color3.fromRGB(255, 255, 255),
	[Enum2.TowerCategory.Intermediate] = RarityColors[Enum2.Rarity.Uncommon],
	[Enum2.TowerCategory.Advanced] = RarityColors[Enum2.Rarity.Rare],
	[Enum2.TowerCategory.Hardcore] = RarityColors[Enum2.Rarity.Legendary],
	[Enum2.TowerCategory.Evolved] = Color3.fromRGB(0, 208, 212),
	[Enum2.TowerCategory.Exclusive] = RarityColors[Enum2.Rarity.Event],
	[Enum2.TowerCategory.Event] = RarityColors[Enum2.Rarity.Event]
}

local function SuggestedTower(props)
	local v2 = useTowerData(props.tower)

	local v3 = v[v2.Properties.Category] or Color3.fromRGB(255, 255, 255)
	local displayName = v2.Properties.DisplayName or props.tower

	local ref = React.useRef(nil)
	local state, setState = React.useState(0)

	local function getTextSize(y) -- 1 equivalent call inferred from this helper
		return (math.round(y * (25 / 154)))
	end

	React.useLayoutEffect(function()
		if not ref.current then
			return
		end

		local v4 = Maid.new()

		local function update() -- 1 equivalent call inferred from this helper
			setState(getTextSize(ref.current.AbsoluteSize.Y)) -- inferred equivalent call
		end

		v4:Mark(ref.current:GetPropertyChangedSignal("AbsoluteSize"):Connect(update))
		update() -- inferred equivalent call
		return function()
			v4:Sweep()
		end
	end, { ref })

	local textSize = math.max(1, (math.round(state * 0.64)))
	local v4 = math.max(1, (math.round(textSize * 0.85)))
	local actionColor = props.actionColor or v3
	local actionText = props.actionText or "View"

	return createElement("Frame", {
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5),
		Position = props.position or UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = props.size or UDim2.fromScale(0.25, 0.25),
		ref = ref
	}, {
		AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1.86 }),
		suggestionText = React.createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.41, 0.3),
			Size = UDim2.fromScale(0.5, 0.13),
			Text = "Suggestion:",
			TextColor3 = Color3.fromRGB(208, 208, 208),
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 123
		}, {
			uIStroke = React.createElement("UIStroke", { Thickness = 2, Transparency = 0.3 })
		}),
		viewButtonContainer = createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.41, 0.69),
			Size = UDim2.fromScale(0.5, 0.16),
			ZIndex = 123
		}, {
			viewButton = createElement(Button, {
				anchorPoint = Vector2.new(0.5, 0.5),
				automaticSize = Enum.AutomaticSize.X,
				color = actionColor,
				dontScale = true,
				padding = { left = UDim.new(0, v4), right = UDim.new(0, v4) },
				position = UDim2.fromScale(0.5, 0.5),
				size = UDim2.fromScale(0.7, 1),
				text = actionText,
				textSize = textSize,
				zIndex = 123,
				onClick = function()
					if props.actionDisabled then
						return
					end

					props.onView(props.tower)
				end
			})
		}),
		towerText = React.createElement(TextMarquee, {
			TextSize = state,
			padding = UDim.new(0.01, 0),
			alwaysMarquee = true,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.41, 0.46),
			Size = UDim2.fromScale(0.5, 0.16),
			Text = displayName,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 123
		}, {
			uIStroke = React.createElement("UIStroke", { Thickness = 3, Transparency = 0.3 }),
			uIGradient = React.createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, v3),
					ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1))
				}),
				Rotation = -90
			})
		}),
		TowerImage = createElement("Frame", {
			Size = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.25, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.15,
			ClipsDescendants = true
		}, {
			icon = createElement("ImageLabel", {
				Size = UDim2.fromScale(1.1, 1.1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Image = Icons.Towers[props.tower] and Icons.Towers[props.tower].Default or "",
				BackgroundTransparency = 1,
				ScaleType = Enum2.ScaleType.Fit
			}),
			suggestionText = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.fromScale(1, 0.3),
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = "Suggested",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 24,
				TextWrapped = true
			}),
			glowImage = createElement("ImageLabel", {
				Size = UDim2.fromScale(1.5, 1.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Image = "rbxassetid://99387764037728",
				BackgroundTransparency = 1,
				ImageColor3 = v3 or Color3.fromRGB(255, 255, 255),
				ImageTransparency = 0.85
			}),
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) }),
			uIStroke = createElement("UIStroke", {
				Color = v3 or Color3.fromRGB(255, 255, 255),
				Transparency = 0,
				Thickness = 1
			}, {
				uIGradient = createElement("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1)
					}),
					Rotation = 90
				})
			}),
			aspectRaito = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
		})
	})
end

return memo(SuggestedTower)