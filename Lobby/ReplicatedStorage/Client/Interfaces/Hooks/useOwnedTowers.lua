local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local TowerStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.TowerStore)

local useEffect = React.useEffect

return function(p)
	local state, setState = React.useState({})
	local v = ReactCharm.useSignalState(TowerStore.getState)

	useEffect(function()
		local v2 = p and p.all == true
		local v3 = {}

		for k, v4 in v do
			if v4.State.OwnerId == Players.LocalPlayer.UserId or v2 then
				v3[k] = v4
			end
		end

		setState(v3)
	end, { v, p and p.all })

	return state
end