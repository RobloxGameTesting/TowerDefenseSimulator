local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Battlepass = ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass

local BattlepassPreview = require(Battlepass.BattlepassPreview)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement

local channel = NewNetwork.Channel("Sandbox")

local function map(p, p2, p3, p4, p5)
	return (p - p2) / (p3 - p2) * (p5 - p4) + p4
end

return function(props)
	local v, v2 = useSpring(props.enabled and 1 or 0, 1, 30 - props.idx * 1.5, true)

	local v3 = useGameStateValue("GlobalModifiersEnabled", {})[props.id]

	local v4 = useSound("Click")

	React.useEffect(function()
		v2(props.enabled and 1 or 0)
	end, { props.enabled })

	local mapped = v:map(function(p)
		return 1 - p
	end)

	return createElement(BattlepassPreview, {
		innerSize = UDim2.fromScale(0.95, 0.95),
		color = v3 and Color3.fromRGB(219, 200, 113) or Color3.fromRGB(58, 58, 58),
		clicked = function()
			v4()
			channel:fireServer("ToggleModifier", props.id)
		end
	}, {
		Tooltip = createElement(Tooltip, {
			Name = props.name,
			Subject = "Modifier",
			Header = props.name,
			Disabled = not props.enabled,
			Content = {
				{ Text = props.description }
			}
		}),
		icon = createElement(ImageLabel, {
			ScaleType = Enum.ScaleType.Fit,
			Image = `rbxassetid://{props.icon}`,
			ImageTransparency = mapped,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.8),
			ZIndex = 2
		})
	})
end