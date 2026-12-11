local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)
local CutsceneStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.CutsceneStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local SkipButton = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.SkipButton)
local useCharmSelector = require(Hooks.useCharmSelector)

local createElement = React.createElement
local memo = React.memo(function()
	return createElement(SkipButton, {
		visible = useCharmSelector(CutsceneStore.getState, function(p)
			return p.enabled and p.skipEnabled
		end),
		onActivated = function()
			CutSceneController.FadeSkipPlayingCutScenes()
		end
	})
end)

return function(props)
	props.setDisplayOrder(999999999)
	props.setIgnoreGuiInset(true)
	props.setScreenInsets(Enum.ScreenInsets.None)

	return createElement(memo)
end