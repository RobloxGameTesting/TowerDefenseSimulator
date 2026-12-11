local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AvatarTowerTrollSpam = require(ReplicatedStorage.Client.Interfaces.Game.Components.AvatarTowerTrollSpam)
local CutsceneStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.CutsceneStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local usePlayerReplicator = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerReplicator)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)

local createElement = React.createElement
local useEffect = React.useEffect

local function AvatarTowerTroll()
	local message = useReplicatedState(usePlayerReplicator(), "AvatarTowerTrollMessage")
	local v = useCharmSelector(CutsceneStore.getState, function(p)
		return p.enabled
	end)

	if type(message) == "string" and not v then
		return createElement(AvatarTowerTrollSpam, { message = message })
	end

	return nil
end

return function(p)
	useEffect(function()
		p.setDisplayOrder(100)
		p.setIgnoreGuiInset(true)
	end, { p.setDisplayOrder, p.setIgnoreGuiInset })

	return createElement(AvatarTowerTroll)
end