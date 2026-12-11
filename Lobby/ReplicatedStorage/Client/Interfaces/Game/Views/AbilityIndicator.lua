local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AbilityIndicator = require(ReplicatedStorage.Client.Interfaces.Game.Components.AbilityIndicator)

local AbilityIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilityIndicatorStore)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local v = {
	Render = function()
		local v = ReactCharm.useSignalState(AbilityIndicatorStore.getState)

		local target = v.target
		local icon = v.icon

		return createElement(AbilityIndicator, {
			Visible = target ~= nil,
			Target = target,
			Icon = icon
		})
	end
}

return function()
	return ReactRoblox.createPortal({ indicator = createElement(v.Render) }, workspace.CurrentCamera, "indicator")
end