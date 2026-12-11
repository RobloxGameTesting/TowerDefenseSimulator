local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local TowerStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.TowerStore)

local React = require(ReplicatedStorage.Shared.UI.React)
local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)

local useEffect = React.useEffect
local useState = React.useState

local v = {
	DisplayName = true,
	GoldenPerks = true,
	Name = true,
	OwnerId = true,
	OwnerName = true,
	Skin = true,
	Team = true,
	Type = true,
	UID = true
}

local function shouldUpdateForField(p: string, p2): boolean -- 1 equivalent call inferred from this helper
	return p2 ~= nil and (v[p] == true or p2[p] == true)
end

local function cloneTowers()
	return table.clone(TowerReplicator.getTowers())
end

local function shouldUpdateForNestedField(p, p2: string): boolean -- 2 equivalent calls inferred from this helper
	if p == true then
		return true
	elseif typeof(p) == "table" then
		return p[p2] == true
	else
		return false
	end
end

return function(p)
	local state, setState = useState(cloneTowers)

	useEffect(function()
		local v2 = Maid.new()
		local v3 = {}

		local function updateTowers() -- 6 equivalent calls inferred from this helper
			setState(cloneTowers())
		end

		local function untrackTower(p2) -- 2 equivalent calls inferred from this helper
			local v4 = v3[p2]

			if not v4 then
				return
			end

			v4:Sweep()
			v3[p2] = nil
		end

		local function trackTower(data)
			if not data or v3[data] then
				return
			end

			local v4 = Maid.new()
			v3[data] = v4

			if p and data.Replicator and data.Replicator.Changed then
				v4:Mark(data.Replicator.Changed:Connect(function(p2)
					if shouldUpdateForField(p2, p) then -- inferred equivalent call
						updateTowers() -- inferred equivalent call
					end
				end))
			end

			if p and p.Attributes and data.Attributes then
				v4:Mark(data.Attributes.Changed:Connect(function(p2)
					if shouldUpdateForNestedField(p.Attributes, p2) then -- inferred equivalent call
						updateTowers() -- inferred equivalent call
					end
				end))
			end

			if p and p.StatusEffects and data.StatusEffectRenderer then
				local v5 = {}

				v4:Mark(data.StatusEffectRenderer.Changed:Connect(function(p2, p3)
					if not (shouldUpdateForNestedField(p.StatusEffects, p2) and v5[p2] ~= p3) then -- inferred equivalent call
						return
					end

					v5[p2] = p3
					updateTowers() -- inferred equivalent call
				end))
			end
		end

		v2:Mark(TowerStore.TowerAdded:Connect(function(p2)
			trackTower(p2)
			updateTowers() -- inferred equivalent call
		end))

		v2:Mark(TowerStore.TowerRemoved:Connect(function(p2)
			untrackTower(p2) -- inferred equivalent call
			updateTowers() -- inferred equivalent call
		end))

		for _, v4 in TowerReplicator.getTowers() do
			trackTower(v4)
		end

		updateTowers() -- inferred equivalent call
		return function()
			for k in v3 do
				untrackTower(k) -- inferred equivalent call
			end

			v2:Sweep()
		end
	end, { p })

	return state
end