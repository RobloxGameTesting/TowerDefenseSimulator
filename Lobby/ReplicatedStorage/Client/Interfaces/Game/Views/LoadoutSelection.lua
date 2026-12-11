local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadOutPicker = require(ReplicatedStorage.Client.Interfaces.Game.Components.LoadOutPicker)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)

local usePlayerReplicatorValue = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerReplicatorValue)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useCallback = React.useCallback
local useMemo = React.useMemo
local memo = React.memo

local channel = NewNetwork.Channel("PlayerManager")

local v = memo(function(_)
	local state, setState = useState(true)
	local startsAt = useMemo(function()
		return workspace:GetServerTimeNow()
	end, { state })

	local v = useCache("Inventory.Skins", {})
	local v2 = useCache("Equipped.Troops", {})

	local v3 = usePlayerReplicatorValue(Players.LocalPlayer, "EquippedTowers", {})
	local loadOuts = useGameStateValue("Loadouts")
	local v4 = useGameStateValue("DisableCustomLoadout")

	local userLoadout = useMemo(function()
		return tbl.reduce(v2, function(p, tower)
			local v5 = v[tower]
			local name = v5 and v5.Name or "Default"

			tbl.insert(p, { tower = tower, skin = name })

			return p
		end, {})
	end, { v, v2 })

	local userLoadoutPicked = useCallback(function()
		channel:fireServer("UserLoadout")
		setState(false)
	end, {})
	local timerFinished = useCallback(function()
		channel:fireServer("SelectLoadout", loadOuts[math.random(1, #loadOuts)].name)
		setState(false)
	end, { loadOuts })
	local loadOutPicked = useCallback(function(p)
		channel:fireServer("SelectLoadout", p)
		setState(false)
	end, {})

	useEffect(function()
		setState(next(v3) == nil)
	end, { v3 })

	if loadOuts then
		return createElement(LoadOutPicker, {
			Visible = state,
			startsAt = startsAt,
			endsAt = startsAt + 60,
			loadOuts = loadOuts,
			userLoadout = userLoadout,
			userLoadoutPicked = userLoadoutPicked,
			timerFinished = timerFinished,
			loadOutPicked = loadOutPicked,
			allowUserLoadout = not v4
		})
	end

	return nil
end)

return function(_)
	if workspace.Type.Value == "Game" then
		return createElement(v)
	end

	return nil
end