local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FakeKickMessage = require(ReplicatedStorage.Client.Interfaces.Components.FakeKickMessage)
local FakeKickStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.FakeKickStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

local createElement = React.createElement

local function render()
	local v = ReactCharm.useSignalState(FakeKickStore.getState)

	if v.enabled then
		return createElement(FakeKickMessage, { kickMessage = v.text })
	end

	return nil
end

return function(p)
	p.setDisplayOrder(999999999)
	p.setIgnoreGuiInset(true)

	return createElement(render)
end