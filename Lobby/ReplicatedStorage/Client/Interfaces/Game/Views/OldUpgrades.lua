local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

require(ReplicatedStorage.Shared.Modules.GameState)

require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)

require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilitiesStore)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
require(ReplicatedStorage.Client.Interfaces.Game.Components.Upgrade)
require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)
require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
require(ReplicatedStorage.Client.Interfaces.Hooks.useView)

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Packages.ReactCharm)
local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local v = {
	Render = function() end
}

return function()
	local playerGui = Players.LocalPlayer.PlayerGui
	local reactUpgrades = playerGui:FindFirstChild("ReactUpgrades") or Create("ScreenGui", {
		Name = "ReactUpgrades",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 1003,
		Parent = playerGui
	})

	reactUpgrades.DisplayOrder = 1003

	return ReactRoblox.createPortal({ upgrades = createElement(v.Render) }, reactUpgrades)
end