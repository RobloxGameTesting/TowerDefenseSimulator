local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local SharedData = ReplicatedStorage.Shared.Data.SharedData

local ConsumableCrateWeights = require(SharedData.ConsumableCrateWeights)
local React = require(ReplicatedStorage.Shared.UI.React)
local TowerCrateWeights = require(SharedData.TowerCrateWeights)

local useCache = require(Hooks.useCache)
local useCrates = require(Hooks.useCrates)
local usePlayerReplicator = require(Hooks.usePlayerReplicator)

local useEffect = React.useEffect
local useMemo = React.useMemo
local useState = React.useState

local function useAvailableCrates(p, p2, flag: boolean?)
	local v = useCrates(flag)
	local v2 = useCache("Inventory.Crates", {}, flag)

	local v3 = usePlayerReplicator()
	local state, setState = useState(0)

	useEffect(function()
		if not v3 then
			setState(0)
			return
		end

		setState(v3:Get("Luck") or 0)

		local connection = v3:GetStateChangedSignal("Luck"):Connect(function(value)
			setState(value or 0)
		end)

		return function()
			connection:Disconnect()
		end
	end, { v3 })

	return (useMemo(function()
		if not (p and p2) then
			return {}
		end

		local result = {}

		for k, v4 in v do
			local owned = v2[k] or 0
			local v5 = v4.Consumables and "consumables" or "skins"

			local success = nil
			local result2 = nil
			local contents = nil

			if owned <= 0 then
				continue
			end

			if v5 == "consumables" then
				contents = v4.Consumables
				success, result2 = pcall(ConsumableCrateWeights, k, state)
			elseif v5 == "skins" then
				contents = v4.Contents
				success, result2 = pcall(TowerCrateWeights, k, p, p2, state)
			end

			local v6 = {
				Type = v5,
				DisplayName = v4.DisplayName,
				Icon = v4.Icon,
				Preview = v4.Preview,
				SkinDisplayNames = v4.SkinDisplayNames,
				Contents = contents,
				Description = v4.Description,
				Owned = owned,
				Category = v4.Category,
				Weights = 0
			}

			if not success then
				result2 = nil
			end

			v6.Weights = result2
			result[k] = v6
		end

		return result
	end, { v, state, v2, p, p2 }))
end

return useAvailableCrates