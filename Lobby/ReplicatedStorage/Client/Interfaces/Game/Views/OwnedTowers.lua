local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Game.Components
local ModelSelection = require(Components.ModelSelection)
local OwnedTower = require(Components.OwnedTower)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)

local CrosshairStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.CrosshairStore)
local NPCReplicator = require(ReplicatedStorage.Client.Modules.Replicators.NPCReplicator)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local SettingsStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SettingsStore)
local TooltipStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.TooltipStore)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useInGameTowers = require(ReplicatedStorage.Client.Interfaces.Hooks.useInGameTowers)

local useTagReplicatorInstance = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicatorInstance)

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)

local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local v = {}

local UserId = Players.LocalPlayer.UserId
local v2 = { Tower = Color3.new(1, 1, 1), Enemy = Color3.new(1, 0, 0) }

function v.Selections()
	local color = useCharmSelector(TooltipStore.getState, function(p)
		if p.tooltipType == "Health" then
			if p.tooltipValue.IsEnemy then
				return v2.Enemy
			end

			return v2.Tower
		elseif p.tooltipType == "Tower" then
			return v2.Tower
		end
	end)

	local target = useCharmSelector(TooltipStore.getState, function(p)
		local tooltipType = p.tooltipType

		if tooltipType == "Tower" or tooltipType == "Health" then
			return p.tooltipValue.Model
		end
	end)

	local v3 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.enabled
	end)

	local target2 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.model
	end)

	local v4 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.valid
	end)

	local target3 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.targetModel
	end)

	local v5 = useCharmSelector(CrosshairStore.getState, function(p)
		return p.enabled
	end)

	local v6 = useTagReplicatorInstance(target2, "TowerReplicator", "Tower")
	local state, setState = React.useState({})

	local shouldDeselect = target == target2 or target == target3

	if shouldDeselect then
		target = nil
	end

	React.useEffect(function()
		local connection = nil

		if v6 and target2 and v3 then
			connection = v6:GetStateChangedSignal("MultipleTargets"):Connect(function(p)
				setState(p)
			end)
			setState(v6:Get("MultipleTargets") or {})
		else
			setState({})
		end

		return function()
			if connection then
				connection:Disconnect()
			end
		end
	end, { v6, target2, v3, target3, target })

	if #state > 0 then
		state = tbl.map(state, function(p)
			local npc = NPCReplicator.GetNPCFromFolder(p)

			if npc then
				return (createElement(ModelSelection, {
					Name = "Target",
					Target = npc.Model,
					Visible = true,
					ShowFill = true,
					Color = v2.Enemy,
					Animate = false
				}))
			end

			return nil
		end)
	end

	local element = createElement(ModelSelection, {
		Name = "Hover",
		Target = target,
		Visible = target ~= nil,
		Color = color,
		ShouldDeselect = shouldDeselect,
		ShowFill = true
	})

	if v5 then
		return React.createElement(React.Fragment, {}, { hovering = element })
	end

	local createElement2 = React.createElement
	local fragment = React.Fragment
	local v7 = {
		allTargets = React.createElement(React.Fragment, {}, state),
		target = createElement(ModelSelection, {
			Name = "Target",
			Target = target3,
			Visible = target2 ~= nil and target3 ~= nil,
			ShowFill = target ~= target3,
			Color = v2.Enemy,
			Animate = false
		}),
		selected = 0,
		hovering = 0
	}

	local selection = {
		Name = "Selection",
		Target = target2,
		Visible = target2 ~= nil,
		Color = 0,
		ShowFill = false
	}

	local color2 = if v4 then v2.Tower else v2.Enemy
	selection.Color = color2
	v7.selected = createElement(ModelSelection, selection)

	v7.hovering = element
	return createElement2(fragment, {}, v7)
end

function v.Render()
	local v3 = useInGameTowers()
	local v4 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.model
	end)

	local v5 = useAtom(ClientAtoms.hideTowerRings)
	local v6 = useCharmSelector(SettingsStore.getState, function(p)
		return p.Game and p.Game["Hide Tower Rings"] == true
	end)

	debug.profilebegin("UIFanout_OwnedTowers")
	local v7 = 1
	local children = {}

	for k, v8 in pairs(v3) do
		local v9

		if v8.OwnerId == UserId then
			v9 = v4 == nil
		else
			v9 = false
		end

		local asset = Asset("Troops", v8.Name)
		local heightOffset, boundary

		if k and k.PrimaryPart then
			heightOffset = k.PrimaryPart:FindFirstChild("HeightOffset") or k.PrimaryPart

			boundary = (asset.Properties.BoundarySize or SharedGameConstants.DEFAULT_BOUNDARY_SIZE) * 2
		end

		children[tostring(v7)] = createElement(OwnedTower, {
			Enabled = not v6 and not v5 and v9,
			Boundary = boundary,
			Target = heightOffset
		})

		v7 += 1
	end

	debug.profileend()

	return createElement("Folder", { Name = "OwnedTowers" }, {
		towers = React.createElement(React.Fragment, {}, children)
	})
end

return function()
	return ReactRoblox.createPortal(
		{ render = createElement(v.Render), selections = createElement(v.Selections) },
		workspace.CurrentCamera,
		"ownedTowers"
	)
end