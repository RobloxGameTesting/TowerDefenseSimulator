local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = ReplicatedStorage.Client
local Modules = Client.Modules
local modules = ReplicatedStorage.Shared.Modules
local Packages = ReplicatedStorage.Packages
local Interfaces = Client.Interfaces
local Components = Interfaces.Components
local Hooks = Interfaces.Hooks

require(Modules.Comma)
require(modules.Enum)
require(Components.IconButton)
require(Interfaces.LegacyInterface.Icons)
require(Interfaces.Contexts.InventoryContext)
require(modules.RarityColors)
local React = require(Packages.React)
local TextLabel = require(Components.TextLabel)
require(Hooks.useProductInfoMap)

local memo = React.memo
local createElement = React.createElement

local color = Color3.fromRGB(185, 185, 185)

local function Tab(props)
	return createElement("Frame", {
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = props.color or color,
		BackgroundTransparency = props.transparency,
		LayoutOrder = props.layoutOrder or 0
	}, {
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) }),
		UIGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 100, 100))
			}),
			Rotation = 90
		}),
		UIStroke = createElement(
			"UIStroke",
			{
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 0.075,
				Transparency = props.transparency,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			},
			{
				UIGradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(138, 138, 138))
					}),
					Rotation = 90
				})
			}
		),
		UIListLayout = createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 0)
		}),
		PaddingFrameLeft = createElement("Frame", {
			Size = UDim2.fromScale(0.025, 0),
			BackgroundTransparency = 1,
			LayoutOrder = 0
		}),
		TextLabel = createElement(TextLabel, {
			Text = props.text,
			Size = UDim2.fromScale(0, 0.65),
			BackgroundTransparency = 1,
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			AutomaticSize = Enum.AutomaticSize.X,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
			StrokeThickness = 1,
			StrokeTransparency = props.transparency,
			TextTransparency = props.transparency,
			LayoutOrder = 1
		}),
		PaddingFrameRight = createElement("Frame", {
			Size = UDim2.fromScale(0.025, 0),
			BackgroundTransparency = 1,
			LayoutOrder = 2
		})
	})
end

return memo(Tab)