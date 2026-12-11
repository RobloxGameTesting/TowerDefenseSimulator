local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DifficultyVote = ReplicatedStorage.Client.Interfaces.Game.Components.DifficultyVote
local Banner = require(DifficultyVote.Banner)
local DifficultyStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.DifficultyStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local createElement = React.createElement
local useEffect = React.useEffect

return function(props)
	local backgroundColor, v = useSpring(Color3.fromRGB(0, 255, 127), 1, 40, true)

	local v2 = useCharmSelector(DifficultyStore.getState, function(p)
		return p.selected
	end)

	useEffect(function()
		if v2 == props.DifficultyText then
			v(Color3.fromRGB(255, 255, 255))
		else
			v(Color3.fromRGB(0, 0, 0))
		end
	end)

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 255, 127),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.new(1, 0, 0, 32),
		ZIndex = 10
	}, {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 12),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		banner = createElement(Banner, {
			NewMode = props.NewMode,
			Revamped = props.Revamped,
			SubTitle = props.SubTitle
		}),
		title = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = backgroundColor,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.new(1, 0, 0, 12),
			ZIndex = 2,
			BackgroundTransparency = 0.5
		}, {
			textLabel = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = props.DifficultyAlias,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 32,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 0, 0, 32)
			}, {
				uIStroke = createElement("UIStroke", { Thickness = 4 })
			}),
			uIGradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		})
	})
end