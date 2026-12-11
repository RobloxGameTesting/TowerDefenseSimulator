local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Battlepass = ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass

local BattlepassPreview = require(Battlepass.BattlepassPreview)
local React = require(ReplicatedStorage.Shared.UI.React)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local createElement = React.createElement

return function(props)
	local state, setState = React.useState(props.value)

	React.useEffect(function()
		setState(props.value)
	end, { props.value })

	local v = useSound("Click")

	return createElement(BattlepassPreview, {
		Size = UDim2.fromScale(0.95, 0.95),
		innerSize = UDim2.fromScale(0.95, 0.95),
		color = state and Color3.fromRGB(219, 200, 113) or Color3.fromRGB(58, 58, 58),
		clicked = function()
			v()
			props.onConfirm(not state)
			setState(not state)
		end,
		AspectRatio = 1
	}, {
		icon = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.8),
			ScaleType = Enum.ScaleType.Fit,
			Image = props.icon,
			ImageTransparency = 0,
			ZIndex = 2
		}),
		name = createElement("TextLabel", {
			Text = props.name,
			TextWrapped = true,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(1, 1),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			TextSize = 24,
			ZIndex = 3
		}, {
			padding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 5),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5)
			}),
			stroke = createElement("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				LineJoinMode = Enum.LineJoinMode.Bevel,
				Thickness = 2,
				Transparency = 0.5
			})
		})
	})
end