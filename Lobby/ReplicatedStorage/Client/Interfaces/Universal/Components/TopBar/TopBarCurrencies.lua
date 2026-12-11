local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local React = require(ReplicatedStorage.Shared.UI.React)
local Seasons = require(ReplicatedStorage.Shared.Data.Seasons)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local TopBarCollectible = require(script.Parent.TopBarCollectible)

local Fragment = React.Fragment
local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local memo = React.memo

local channel = Network.Channel("Seasons")

local v = memo(function(p)
	local layoutOrder = p.LayoutOrder

	local season = p.season
	local name = season and season.name or ""

	local state, setState = useState(0)

	useEffect(function()
		if name == "" then
			return
		end

		local thread = task.spawn(function()
			setState(channel:InvokeServer("GetSeasonValue", name))
		end)

		local connection = Seasons.getSeasonChangedSignal(name):Connect(function(p2)
			setState(p2)
		end)

		return function()
			task.cancel(thread)
			connection:Disconnect()
		end
	end, { name })

	return createElement(TopBarCollectible, {
		LayoutOrder = layoutOrder,
		icon = season.currency.icon,
		amount = state
	})
end)

local function CustomCurrencies(_)
	local state, setState = useState({})

	useEffect(function()
		local function updateSeasons()
			setState(function(p)
				local activeSeasons = Seasons.ActiveSeasons

				if tbl.deepCompare(p, activeSeasons) then
					return p
				end

				return tbl.clone(activeSeasons)
			end)
		end

		local updatedSeasonsConnection = Seasons.UpdatedSeasons:Connect(function()
			setState(function(p)
				local activeSeasons = Seasons.ActiveSeasons

				if tbl.deepCompare(p, activeSeasons) then
					return p
				end

				return tbl.clone(activeSeasons)
			end)
		end)
		setState(function(p)
			local activeSeasons = Seasons.ActiveSeasons

			if tbl.deepCompare(p, activeSeasons) then
				return p
			end

			return tbl.clone(activeSeasons)
		end)

		return function()
			updatedSeasonsConnection:Disconnect()
		end
	end, {})
	local v2 = 1
	local children = {}

	for k, season in pairs(state) do
		if not season.currency then
			continue
		end

		children[k] = createElement(v, {
			season = season,
			LayoutOrder = -v2
		})

		v2 += 1
	end

	return createElement(Fragment, {}, children)
end

return memo(CustomCurrencies)