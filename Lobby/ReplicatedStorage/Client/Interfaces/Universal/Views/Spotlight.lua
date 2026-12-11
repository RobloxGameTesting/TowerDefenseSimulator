local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Spotlight = require(ReplicatedStorage.Client.Interfaces.Game.Components.Spotlight)
local SpotlightStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SpotlightStore)

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local createElement = React.createElement
local useRef = React.useRef

return function(_)
	local v = ReactCharm.useSignalState(SpotlightStore.getState)
	local rootRef = useRef()
	local current

	if v.selected then
		current = v.objects[v.selected]
	end

	rootRef.current = current

	return createElement(Spotlight, {
		rootRef = rootRef,
		visible = rootRef.current ~= nil
	})
end