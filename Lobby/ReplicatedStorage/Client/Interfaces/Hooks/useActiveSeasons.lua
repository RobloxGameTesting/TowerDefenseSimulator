local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local Seasons = require(ReplicatedStorage.Shared.Data.Seasons)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)

local useState = React.useState

local function getActiveSeasons()
	return tbl.keys(Seasons.ActiveSeasons)
end

local function useActiveSeasons()
	local state, setState = useState(getActiveSeasons)

	useEvent(Seasons.UpdatedSeasons, function()
		setState(getActiveSeasons())
	end)

	return state
end

return useActiveSeasons