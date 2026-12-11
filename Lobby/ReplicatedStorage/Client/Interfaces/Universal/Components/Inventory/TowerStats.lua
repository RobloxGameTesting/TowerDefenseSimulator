local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local React = require(ReplicatedStorage.Shared.UI.React)
local Sift = require(ReplicatedStorage.Packages.Sift)
require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)

local createElement = React.createElement

local function stat(p)
	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1.25,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 80)
		},
		{
			UIScale = createElement("UIScale", { Scale = 1 }),
			UIListLayout = createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 10)
			}),
			imageLabel = createElement(
				"ImageLabel",
				{
					BackgroundTransparency = 1,
					Image = p.image,
					ScaleType = Enum.ScaleType.Fit,
					Size = UDim2.fromScale(0.8, 0.8)
				},
				{
					UIAspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
				}
			),
			textLabel = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.4, 0.5),
				Size = UDim2.fromScale(2, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = Comma((tonumber(p.title))),
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left
			}, {
				uIStroke = createElement("UIStroke", { Thickness = 2 })
			})
		}
	)
end

local function TowerStats(props)
	local children = {}

	for _, stat2 in props.stats do
		table.insert(
			children,
			createElement(stat, {
				title = stat2.title,
				image = stat2.image,
				sizeMult = stat2.sizeMult
			})
		)
	end

	local v = not useMediaQuery("large")

	return createElement("Frame", Sift.Dictionary.join({
		Position = props.Position or UDim2.fromScale(0.112958, 0.124986),
		Size = props.Size or UDim2.fromScale(0.1, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 3,
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0)
	}, props.native), {
		uIScale = createElement("UIScale", {
			Scale = props.scale or v and 1.5 or 1
		}),
		uIAspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 0.25 }),
		uIListLayout = createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalFlex = "Fill",
			Padding = UDim.new(0, 0)
		}),
		items = createElement(React.Fragment, nil, children)
	})
end

return React.memo(TowerStats)