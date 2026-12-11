local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Battlepass = ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass

local BattlepassPreview = require(Battlepass.BattlepassPreview)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local NewUnits = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewUnits)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local useUnitStats = require(ReplicatedStorage.Client.Interfaces.Hooks.useUnitStats)

local createElement = React.createElement
local useMemo = React.useMemo

local channel = NewNetwork.Channel("Sandbox")

return function(props)
	local v = useUnitStats(props.name)
	local v2

	if v then
		if v.Default.Defaults then
			v2 = v.Default.Defaults.Health
		else
			v2 = v.Default.Health
		end
	else
		v2 = 0
	end

	local v3, v4 = useSpring(props.enabled and 1 or 0, 1, 30 - props.idx * 1.5, true)

	local v5 = useSound("Click")

	React.useEffect(function()
		v4(props.enabled and 1 or 0)
	end, { props.enabled })

	local mapped = v3:map(function(p)
		return 1 - p
	end)

	local image = useMemo(function()
		local name = props.name

		if not name and name ~= "" then
			return ""
		end

		local newUnits = NewUnits(name)
		return newUnits and newUnits.Icon or ""
	end, { props.name })

	return createElement(BattlepassPreview, {
		Size = UDim2.fromScale(1, 1),
		color = Color3.fromRGB(58, 58, 58),
		clicked = function()
			v5()
			channel:fireServer("SpawnUnit", props.name)
		end
	}, {
		Tooltip = createElement(Tooltip, {
			Name = props.name,
			Subject = "Unit Stats",
			Header = props.name,
			Disabled = not props.enabled,
			Content = {
				{ Icon = Icons.EnemyHealth, Text = Comma(v2) }
			}
		}),
		icon = createElement(ImageLabel, {
			BackgroundTransparency = 1,
			Image = image,
			ImageTransparency = mapped,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.95, 0.95),
			ZIndex = 2
		})
	})
end