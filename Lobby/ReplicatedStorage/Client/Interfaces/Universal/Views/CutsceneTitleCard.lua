local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutsceneTitleCardContent = require(ReplicatedStorage.Client.Interfaces.Universal.Components.CutsceneTitleCardContent)
local React = require(ReplicatedStorage.Shared.UI.React)
local SubtitleStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SubtitleStore)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)

local createElement = React.createElement
local useEffect = React.useEffect

local function CutsceneTitleCardApp()
	if useCharmSelector(SubtitleStore.getDirectorPreviewEnabled, function(p)
		return p
	end) then
		return nil
	end

	return createElement(CutsceneTitleCardContent)
end

return function(props)
	useEffect(function()
		props.setDisplayOrder(1002)
		props.setIgnoreGuiInset(true)
		props.setScreenInsets(Enum.ScreenInsets.None)
	end, { props.setDisplayOrder, props.setIgnoreGuiInset, props.setScreenInsets })

	return createElement(CutsceneTitleCardApp)
end