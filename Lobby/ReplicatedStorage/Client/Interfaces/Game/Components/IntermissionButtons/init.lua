local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local Button = require(script.Button)
local Scale = require(script.Parent.Scale)

return function(props)
	return React.createElement(
		"Frame",
		{
			Size = props.Size,
			Position = props.Position,
			AnchorPoint = props.AnchorPoint,
			BackgroundTransparency = 1
		},
		{
			uiListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 16),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			scale = createElement(Scale, { Min = 0.8, Max = 1 }),
			inventory = not (props.IsPvp and props.IsRanked) and createElement(Button, {
				Size = UDim2.fromOffset(150, 50),
				Position = UDim2.new(0, 0, 1, 40),
				Icon = "rbxassetid://5547582257",
				Title = "Inventory",
				LayoutOrder = 0,
				AnchorPoint = Vector2.new(0.5, 0.5),
				ButtonColor = Color3.fromRGB(255, 170, 0),
				TextSize = 20,
				OnClick = props.OnInventoryClick
			}),
			ready = createElement(Button, {
				Size = UDim2.fromOffset(200, 60),
				Position = UDim2.new(0, 0, 1, 40),
				Icon = "rbxassetid://3642321726",
				Title = `Ready ({props.ReadyPlayers or 0}/{props.TotalPlayers or 1})`,
				LayoutOrder = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				ButtonColor = Color3.fromRGB(6, 255, 68),
				TextSize = 24,
				OnClick = props.OnReadyClick,
				Disabled = props.ReadyDisabled
			}),
			veto = createElement(Button, {
				Size = UDim2.fromOffset(150, 50),
				Position = UDim2.new(0, 0, 1, 40),
				Icon = "rbxassetid://9674219565",
				Title = `Veto ({props.VetoPlayers or 0}/{props.TotalVetoPlayers or 1})`,
				LayoutOrder = 2,
				AnchorPoint = Vector2.new(0.5, 0.5),
				ButtonColor = Color3.fromRGB(255, 60, 60),
				TextSize = 20,
				OnClick = props.OnVetoClick,
				Disabled = props.VetoDisabled
			})
		}
	)
end