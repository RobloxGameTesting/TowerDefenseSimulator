local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Interfaces.Game.Components.PVP.PVPTowerInventoryHeader)
local PVPTowerInventory = require(script.Parent.PVPTowerInventory)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useBinding = React.useBinding

local v = { 11643, 16983447, 49601674, 19004289 }

return function(p)
	local element = createElement(function()
		return createElement(PVPTowerInventory, {
			Size = UDim2.fromScale(0.5, 0.7),
			Position = UDim2.fromScale(0.5, 0.55),
			AnchorPoint = Vector2.new(0.5, 0.5),
			equippedConsumables = {},
			equippedTowers = { "Scout", "Minigunner", "Commander", "Pyromancer" },
			towerInventory = {
				Scout = { Skin = "Fallen" },
				Sniper = { Skin = "Default" },
				Minigunner = { Skin = "Golden" },
				Commander = { Skin = "Plushie" },
				Pyromancer = { Skin = "Golden" }
			},
			bansPerPlayer = { [v[1]] = 2, [v[2]] = 2, [v[3]] = 2, [v[4]] = 2 },
			redPlayers = { v[1], v[2] },
			bluePlayers = { v[3], v[4] },
			towerClicked = function(_) end
		}, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end