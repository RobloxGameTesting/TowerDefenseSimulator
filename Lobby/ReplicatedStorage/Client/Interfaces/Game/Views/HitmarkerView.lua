local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hitmarker = require(ReplicatedStorage.Client.Interfaces.Game.Components.Hitmarker)
local HitmarkerStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.HitmarkerStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

local createElement = React.createElement

local function render()
	local v = ReactCharm.useSignalState(HitmarkerStore.getState)

	local children = {}

	for k, _ in v do
		children[k] = createElement(Hitmarker)
	end

	return createElement(React.Fragment, nil, children)
end

return function(p)
	p.setDisplayOrder(9)
	p.setIgnoreGuiInset(true)

	return createElement(render)
end