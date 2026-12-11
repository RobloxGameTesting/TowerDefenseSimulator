local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local TooltipStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.TooltipStore)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useChild = require(ReplicatedStorage.Client.Interfaces.Hooks.useChild)
local useInGameTowers = require(ReplicatedStorage.Client.Interfaces.Hooks.useInGameTowers)
local usePrimaryPart = require(ReplicatedStorage.Client.Interfaces.Hooks.usePrimaryPart)
local useUserSetting = require(ReplicatedStorage.Client.Interfaces.Hooks.useUserSetting)

local TowerBuffs = require(ReplicatedStorage.Client.Interfaces.Game.Components.TowerBuffs)

local createElement = React.createElement
local createPortal = ReactRoblox.createPortal
local memo = React.memo

local v = {
	"Discount",
	"Cooldown",
	Enum2.StatusEffect.Fatigue,
	"Damage",
	Enum2.StatusEffect.Hidden,
	"Range",
	Enum2.StatusEffect.Scared,
	Enum2.StatusEffect.DisableDiscount,
	Enum2.StatusEffect.HiddenExposed,
	Enum2.StatusEffect.Coordination,
	Enum2.StatusEffect.SharedOptics,
	Enum2.StatusEffect.FireworkBuff
}

local set = {}

for _, v2 in v do
	set[v2] = true
end

local function useTowerBuffs(instance)
	local state, setState = React.useState({})

	React.useEffect(function()
		if not instance then
			setState({})
			return
		end

		local v2 = {}

		local function updateBuffs()
			local v3 = {}

			for _, childName in v do
				local child = instance:FindFirstChild(childName)

				if not child then
					continue
				end

				local value = child.Value

				if typeof(value) == "number" and value > 0 then
					tbl.insert(v3, { name = childName, value = value })
				end
			end

			setState(v3)
		end

		local function watchChild(child) -- 1 equivalent call inferred from this helper
			if set[child.Name] and not v2[child] then
				v2[child] = child:GetPropertyChangedSignal("Value"):Connect(updateBuffs)
			end
		end

		local v3 = {}

		for _, child in instance:GetChildren() do
			if not set[child.Name] or v2[child] then
				continue
			end

			v2[child] = child:GetPropertyChangedSignal("Value"):Connect(updateBuffs)
		end

		tbl.insert(v3, instance.ChildAdded:Connect(function(child)
			watchChild(child) -- inferred equivalent call
			updateBuffs()
		end))

		tbl.insert(v3, instance.ChildRemoved:Connect(function(child)
			local connection = v2[child]

			if connection then
				connection:Disconnect()
				v2[child] = nil
			end

			if set[child.Name] then
				updateBuffs()
			end
		end))

		updateBuffs()

		return function()
			for _, connection in v3 do
				connection:Disconnect()
			end

			for k, connection in v2 do
				connection:Disconnect()
				v2[k] = nil
			end
		end
	end, { instance })

	return state
end

local v2 = memo(function(props)
	local model = props.model

	local adornee = usePrimaryPart(model)
	local buffs = useTowerBuffs(useChild(model, "Display"))
	local alwaysDisplayTowerBuffs = props.alwaysDisplayTowerBuffs or props.isHovered or props.isSelected

	if adornee and alwaysDisplayTowerBuffs and #buffs ~= 0 then
		return createPortal({
			allBuffs = createElement(TowerBuffs, { adornee = adornee, buffs = buffs })
		}, adornee, "BuffsDisplay")
	end
end)

return function()
	local v3 = useInGameTowers()
	local v4 = useCharmSelector(TooltipStore.getState, function(p)
		local tooltipValue = p.tooltipValue

		if p.tooltipType == "Tower" and tooltipValue then
			return tooltipValue.Model
		end

		return nil
	end)

	local v5 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.model
	end)

	local alwaysDisplayTowerBuffs = useUserSetting("Always Display Tower Buffs", false)

	debug.profilebegin("UIFanout_TowerBuffs")
	local reduced = tbl.reduce(v3, function(p, p2, model)
		p[p2.UID] = createElement(v2, {
			model = model,
			alwaysDisplayTowerBuffs = alwaysDisplayTowerBuffs,
			isHovered = v4 == model,
			isSelected = v5 == model
		})

		return p
	end, {})
	debug.profileend()

	return createElement(React.Fragment, {}, {
		children = createElement(React.Fragment, {}, reduced)
	})
end