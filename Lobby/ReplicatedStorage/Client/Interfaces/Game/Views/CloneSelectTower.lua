local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CircularRangeRing = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewTowerRange.CircularRangeRing)
local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local HackerTowerBilboard = require(ReplicatedStorage.Client.Interfaces.Game.Components.HackerTowerBilboard)
local React = require(ReplicatedStorage.Shared.UI.React)

local SelectClonedTower = require(ReplicatedStorage.Client.Interfaces.Game.Components.SelectClonedTower)
local TowerDisplayName = require(ReplicatedStorage.Shared.Modules.TowerDisplayName)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)
local useAtomBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtomBinding)
local useDeviceType = require(ReplicatedStorage.Client.Interfaces.Hooks.useDeviceType)
local useGameRule = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameRule)
local useMouse = require(ReplicatedStorage.Client.Interfaces.Hooks.useMouse)
local useOwnedTowers = require(ReplicatedStorage.Client.Interfaces.Hooks.useOwnedTowers)
local usePlayerCash = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerCash)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local createElement = React.createElement
local joinBindings = React.joinBindings

local v = {
	Cancel = {
		Key = Enum2.KeyCode.Q,
		ActionText = "Cancel",
		Layout = 2,
		ScaleMultiplier = 0.4,
		useBackground = false
	}
}

local v2 = {
	Cancel = {
		Key = Enum2.KeyCode.ButtonB,
		ActionText = "Cancel",
		Layout = 2,
		ScaleMultiplier = 0.4,
		useBackground = false
	}
}

local function render()
	local v3, v4 = useMouse()
	local v5 = useDeviceType()
	local v6 = useAtom(ClientAtoms.cloneTowerAtom)
	local ownedTowersOnly = v6.ownedTowersOnly == true
	local v7 = useOwnedTowers({
		all = not ownedTowersOnly
	})
	local v8 = usePlayerCash()
	local v9 = useGameRule("InfiniteCash")

	local v10 = useAtomBinding(ClientAtoms.cloneTowerRangeRing)
	local state, setState = React.useState(false)
	local ref = React.useRef(nil)

	React.useEffect(function()
		local rangeRingPart = Instance.new("Part")
		rangeRingPart.Name = "RangeRingPart"
		rangeRingPart.Size = Vector3.new(1, 1, 1)
		rangeRingPart.Transparency = 1
		rangeRingPart.CanCollide = false
		rangeRingPart.CanQuery = false
		rangeRingPart.Anchored = true
		rangeRingPart.Parent = workspace.Trash

		ref.current = rangeRingPart
	end, {})

	useReactBindings(function(p)
		if p.enabled ~= v10.enabled then
			setState(p.enabled)
		end

		if ref.current then
			ref.current.Position = p.position
		end
	end, { v10 }, { ref })

	local binds = v5 == "PC" and v or v2

	local mapped = joinBindings({ v3, v4 }):map(function(list)
		local item = list[1]
		local item2 = list[2]
		return UDim2.fromOffset(item + 4, item2 - 4)
	end)

	local children = {}
	local children2 = {}
	local allowHolograms = v6.allowHolograms == true
	local dontSelectList = v6.dontSelectList
	local set = {}

	if type(dontSelectList) == "table" then
		for k, dontSelect in dontSelectList do
			if type(k) == "number" and type(dontSelect) == "string" then
				set[dontSelect] = true
			elseif type(k) == "string" and dontSelect == true then
				set[k] = true
			end
		end
	end

	local selected

	if type(v6.selected) == "table" then
		selected = v6.selected
	end

	for k, v11 in v7 do
		if not (k and k.Parent and (not v6.dontSelectModel or k ~= v6.dontSelectModel) and v11.State.Name ~= v6.dontSelect) then
			continue
		end

		if
			set[v11.State.Name]
			or not (not v11.StatusEffectRenderer or not v11.StatusEffectRenderer:has(Enum2.StatusEffect.Hologram) or allowHolograms)
		then
			continue
		end

		local v12 = selected and k == selected.Model

		local v13 = v11.State.TotalSpent * (v6.costPercent or 100) / 100 <= v8
		local v14 = v9 and true or v13
		local resolved = TowerDisplayName.resolve(v11.State.Name, v11, k)

		if v14 then
			children2[k] = createElement(HackerTowerBilboard, { Model = k, DisplayName = resolved })
		end

		children[k] = createElement("Highlight", {
			DepthMode = Enum2.HighlightDepthMode.Occluded,
			FillColor = v14 and (v12 and Color3.fromRGB(219, 219, 219) or Color3.fromRGB(37, 153, 255)) or Color3.fromRGB(227, 22, 22),
			OutlineColor = v14 and (v12 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(107, 228, 255)) or Color3.fromRGB(255, 87, 87),
			Adornee = k
		})
	end

	local fragment = React.Fragment
	local v11 = {
		nil,
		rangeRing = state and createElement(CircularRangeRing, {
			target = ref.current,
			radius = v10:map(function(p)
				return p.range
			end),
			color = v10:map(function(p)
				return p.color
			end),
			alwaysOnTop = true,
			towerCircle = true,
			towerCircleRange = v10:map(function(p)
				return p.towerBoundary
			end)
		})
	}

	local v12 = v6.enabled

	if v12 then
		local fragment2 = React.Fragment
		local children3 = {
			towers = createElement(React.Fragment, nil, children2),
			window = 0,
			highLightedTowers = 0
		}
		local v13 = {
			Position = mapped,
			TowerName = selected and TowerDisplayName.resolve(selected.Name, selected, selected.Model),
			Binds = binds,
			Cost = 0,
			Percent = 0
		}
		local cost

		if (v6.costPercent or 0) > 0 and selected then
			cost = selected.TotalSpent
		end

		v13.Cost = cost

		v13.Percent = v6.costPercent
		children3.window = createElement(SelectClonedTower, v13)

		children3.highLightedTowers = createElement(React.Fragment, nil, children)
		v12 = createElement(fragment2, nil, children3)
	end

	v11[1] = v12
	return createElement(fragment, nil, v11)
end

return function(_)
	return createElement(render, {})
end