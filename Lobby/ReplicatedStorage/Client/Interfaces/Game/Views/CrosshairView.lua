local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Crosshair = require(ReplicatedStorage.Client.Interfaces.Game.Components.Crosshair)
local CrosshairStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.CrosshairStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local LocalPlayer = Players.LocalPlayer
local createElement = React.createElement

local function render(p)
	if useCharmSelector(CrosshairStore.getState, function(p2)
		return p2.enabled
	end) then
		return createElement(Crosshair, { spread = p.spread })
	end
end

return function()
	if not Players.LocalPlayer.PlayerGui:FindFirstChild("Crosshair") then
		Create("ScreenGui", {
			Name = "ReactGameCrosshair",
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			IgnoreGuiInset = true,
			DisplayOrder = 999999998,
			Parent = Players.LocalPlayer.PlayerGui
		})
	end

	local spread = useCharmBinding(CrosshairStore.getState, function(p)
		return p.spread
	end)

	return ReactRoblox.createPortal({
		Frame = createElement(render, { spread = spread })
	}, LocalPlayer.PlayerGui.ReactGameCrosshair)
end