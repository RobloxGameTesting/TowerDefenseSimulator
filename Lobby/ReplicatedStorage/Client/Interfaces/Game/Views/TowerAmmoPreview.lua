local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactRoblox)
local GatlingGunAmmo = require(ReplicatedStorage.Client.Interfaces.Game.Components.GatlingGunAmmo)
local TowerAmmoStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.TowerAmmoStore)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)

local LocalPlayer = Players.LocalPlayer

local createElement = React.createElement

local function render()
	local visible = useCharmSelector(TowerAmmoStore.getState, function(p)
		return p.enabled
	end)

	local v = useCharmBinding(TowerAmmoStore.getState)

	return createElement(GatlingGunAmmo, {
		MaxAmmo = v:map(function(p)
			return p.maxAmmo
		end),
		Ammo = v:map(function(p)
			return p.ammo
		end),
		Reloading = v:map(function(p)
			return p.reloading
		end),
		Position = UDim2.new(0.5, 0, 0.5, 50),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(200, 16),
		Visible = visible
	})
end

return function(p)
	p.setDisplayOrder(1)
	p.setIgnoreGuiInset(true)

	return createElement(render)
end