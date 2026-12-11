local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HalloweenArrivalPrompt = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.HalloweenArrivalPrompt)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local useAttribute = require(ReplicatedStorage.Client.Interfaces.Hooks.useAttribute)

local LocalPlayer = Players.LocalPlayer
local channel = NewNetwork.Channel("HalloweenArrival")

local v = false

local function HalloweenArrivalView(p)
	local v2 = useAttribute(LocalPlayer, "ShowHalloweenArrivalPrompt", false) == true
	local visible, v3 = React.useBinding(false)

	React.useEffect(function()
		p.setDisplayOrder(100)
	end, { p.setDisplayOrder })

	React.useEffect(function()
		v3(v2 and not v)
	end, { v2 })

	return React.createElement(HalloweenArrivalPrompt, {
		visible = visible,
		onAction = function()
			channel:fireServer("Teleport")
		end,
		onClose = function()
			v = true
			v3(false)
		end
	})
end

return HalloweenArrivalView