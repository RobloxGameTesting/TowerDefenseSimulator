local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local CutsceneStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.CutsceneStore)
local Letterbox = require(ReplicatedStorage.Client.Interfaces.Game.Components.Letterbox)
local React = require(ReplicatedStorage.Shared.UI.React)
local useCharmSelector = require(Hooks.useCharmSelector)

local createElement = React.createElement
local memo = React.memo(function()
	local visible = useCharmSelector(CutsceneStore.getState, function(p)
		return p.enabled and p.letterboxEnabled
	end)

	local aspectRatio = useCharmSelector(CutsceneStore.getState, function(p)
		return p.aspectRatio or 7 / 3
	end)

	return createElement(Letterbox, {
		visible = visible,
		barColor = Color3.fromRGB(0, 0, 0),
		aspectRatio = aspectRatio,
		zIndex = 999
	})
end)

return function(props)
	props.setDisplayOrder(10)
	props.setIgnoreGuiInset(true)
	props.setScreenInsets(Enum.ScreenInsets.None)

	return createElement(memo)
end