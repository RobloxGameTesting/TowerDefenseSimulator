local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loadouts = require(script.Parent.Loadouts)
local React = require(ReplicatedStorage.Shared.UI.React)

local function render(_)
	local state, setState = React.useState({})

	local state2, setState2 = React.useState({
		{
			Name = "Wow this is cool",
			Towers = { "Hacker", "Scout", "Sniper", "Shotgunner" }
		}
	})

	return React.createElement(Loadouts, {
		loadouts = state2,
		towerInventory = state,
		towersToDisplay = { "Hacker", "Engineer", "Shotgunner", "Sniper", "Medic" },
		onEquipLoadout = function(p)
			setState(p.Towers)
		end,
		onRenameLoadout = function(p, name)
			setState2(function(p2)
				local clone = table.clone(p2)
				clone[p].Name = name
				return clone
			end)
		end,
		level = 10,
		numLoadoutsCanCreate = 3
	})
end

return {
	react = React,
	reactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox),
	controls = {},
	story = function(p)
		return React.createElement(render, p)
	end
}