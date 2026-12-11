local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Container = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents.Container)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local StatsNumberEntry = require(script.Parent.StatsNumberEntry)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement

local v = {
	Price = { min = 0, max = 9999999 },
	Cost = { min = 0, max = 9999999 },
	Limit = { min = 0, max = 100 },
	Income = { min = 0, max = 9999999 },
	Cooldown = { min = 0.01, max = 100 },
	Damage = { min = 0, max = 9999999 }
}

return function(props)
	local v2, v3 = useSpring(0, 1, 30, true)

	local v4 = v[props.statName or props.name] or { min = 0.01, max = 100 }

	return createElement("Frame", {
		Size = UDim2.fromScale(1, 0.15),
		BackgroundTransparency = 1,
		[React.Event.MouseEnter] = function()
			v3(1)
		end,
		[React.Event.MouseLeave] = function()
			v3(0)
		end
	}, {
		bg = createElement(Container, {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = Color3.fromRGB(27, 27, 27),
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			ZIndex = -1,
			CornerRadius = 8,
			StrokeColor = Color3.fromRGB(90, 90, 90),
			StrokeThickness = 2,
			ClipsDescendants = true
		}, {
			padding = createElement("UIPadding", {
				PaddingTop = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10)
			}),
			titleContainer = createElement("Frame", {
				Size = UDim2.fromScale(1, 0.4),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				BackgroundTransparency = 1,
				LayoutOrder = 1
			}, {
				list = createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 15)
				}),
				icon = createElement(
					ImageLabel,
					{
						Image = props.icon,
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						LayoutOrder = 0
					},
					{
						aspect = createElement("UIAspectRatioConstraint", {})
					}
				),
				name = createElement(TextLabel, {
					Size = UDim2.fromScale(0.5, 1),
					Position = UDim2.fromScale(0, 0),
					AnchorPoint = Vector2.new(0, 0),
					LayoutOrder = 1,
					Text = props.name,
					FontWeight = "Black",
					StrokeThickness = 4,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center
				})
			}),
			descriptionContainer = createElement(
				"Frame",
				{
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					LayoutOrder = 2,
					ClipsDescendants = false
				},
				{
					description = createElement(TextLabel, {
						Size = UDim2.fromScale(1, 0.2),
						AnchorPoint = Vector2.new(0, 1),
						LayoutOrder = 1,
						Text = `{props.description} ({v4.min} - {v4.max})`,
						Transparency = v2:map(function(p)
							return 1 - p
						end),
						Position = v2:map(function(p)
							return UDim2.fromScale(0.01, 1.5):Lerp(UDim2.fromScale(0.01, 1.1), p)
						end),
						FontWeight = "Medium",
						StrokeThickness = 4,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center
					})
				}
			),
			inputContainer = createElement("Frame", {
				Size = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.fromScale(1, 0.5),
				BackgroundTransparency = 1,
				LayoutOrder = 3
			}, {
				input = createElement(StatsNumberEntry, {
					min = v4.min,
					max = v4.max,
					baseValue = props.value,
					activate = props.onConfirm
				})
			})
		})
	})
end