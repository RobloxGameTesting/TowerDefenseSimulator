local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Battlepass = ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass
local Shared = ReplicatedStorage.Client.Controllers.Shared

local BattlepassPreview = require(Battlepass.BattlepassPreview)
local ConsumableController = require(Shared.ConsumableController)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)

local usePlayerReplicatorValue = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerReplicatorValue)
local useRightClickMenu = require(ReplicatedStorage.Client.Interfaces.Hooks.useRightClickMenu)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local createElement = React.createElement
local channel = NewNetwork.Channel("Sandbox")
local LocalPlayer = Players.LocalPlayer

return function(props)
	local ref = React.useRef(nil)

	local v = usePlayerReplicatorValue(LocalPlayer, "EquippedConsumables", {})
	local index = table.find(v, props.id)

	local v2 = useSound("Click")

	useRightClickMenu(ref, {
		[index and "Unequip" or "Equip"] = function()
			channel:fireServer("EquipConsumable", not index, props.id)
		end
	})

	return createElement(BattlepassPreview, {
		innerSize = UDim2.fromScale(1, 1),
		color = index and Color3.fromRGB(219, 200, 113) or Color3.fromRGB(58, 58, 58),
		reference = ref,
		clicked = function()
			v2()
			ConsumableController.Equip(props.id)
		end
	}, {
		Tooltip = createElement(Tooltip, {
			Name = props.name,
			Subject = "Consumable",
			Header = props.name,
			Disabled = not props.enabled,
			Content = {
				{ Text = props.description }
			}
		}),
		icon = createElement(ImageLabel, {
			Image = `rbxassetid://{props.icon}`,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.8),
			ZIndex = 2
		})
	})
end