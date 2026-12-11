local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local v = {
	Cooldown = "rbxassetid://5652595271",
	Discount = "rbxassetid://5652597075",
	[Enum2.StatusEffect.Fatigue] = "rbxassetid://5652596037",
	Damage = "rbxassetid://5652595012",
	[Enum2.StatusEffect.Hidden] = "rbxassetid://5652660508",
	Range = "rbxassetid://5652596533",
	[Enum2.StatusEffect.Scared] = "rbxassetid://10396577103",
	[Enum2.StatusEffect.DisableDiscount] = "rbxassetid://128447486371630",
	[Enum2.StatusEffect.FireworkBuff] = "rbxassetid://114727715199473",
	[Enum2.StatusEffect.Coordination] = "rbxassetid://114589404718941",
	[Enum2.StatusEffect.SharedOptics] = "rbxassetid://138731994983910"
}

local AbilitiesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilitiesStore)
local AbilityAmmoStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilityAmmoStore)
local CrosshairStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.CrosshairStore)

local LockedAbilitiesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.LockedAbilitiesStore)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)

local AbilityStateConfig = require(ReplicatedStorage.Shared.Modules.AbilityStateConfig)
local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local ExtraRangeRings = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewTowerRange.ExtraRangeRings)
local GameRules = require(ReplicatedStorage.Shared.Modules.GameRules)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
require(ReplicatedStorage.Shared.Modules.Render)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Troops")
local LocalPlayer = Players.LocalPlayer
local USE_OWNER_ABILITY_STATE = AbilityStateConfig.USE_OWNER_ABILITY_STATE

local v2 = {
	"Discount",
	"Cooldown",
	Enum2.StatusEffect.Fatigue,
	"Damage",
	Enum2.StatusEffect.Hidden,
	"Range",
	Enum2.StatusEffect.Scared,
	Enum2.StatusEffect.DisableDiscount
}

local v3 = { Enum2.StatusEffect.Coordination, Enum2.StatusEffect.SharedOptics, Enum2.StatusEffect.FireworkBuff }

local _ = { fireImmediately = false }

local function getTowerDisplayName(p, value: string, p2) -- 1 equivalent call inferred from this helper
	local displayName = p and (p.DisplayName or p.Replicator and p.Replicator:Get("DisplayName"))

	if displayName then
		value = displayName
	else
		value = p2 and p2.Properties and p2.Properties.DisplayName or value
	end

	return value
end

local function getQueueUnits(queues)
	local queueUnits = {}

	if not queues then
		return queueUnits
	end

	local allStates = queues:GetAllStates()

	for k, allState in allStates do
		local match = k:match("^(.+)_time$")

		if not match then
			continue
		end

		local allState2 = allStates[match]

		if allState2 then
			tbl.insert(queueUnits, { id = match, interval = allState, started = allState2 })
		end
	end

	return queueUnits
end

local UpgradeHandler = {}

local troopHandler = require(script:WaitForChild("troopHandler"))

local Assets = ReplicatedStorage:WaitForChild("Assets")

local Effects = Assets:WaitForChild("Effects")
Assets:WaitForChild("Templates"):WaitForChild("Cards"):WaitForChild("Buffs")

Effects:WaitForChild("Client")

UpgradeHandler._troopCache = {}
UpgradeHandler._moduleCache = {}
UpgradeHandler._entityCache = {}

UpgradeHandler._troopConnections = Maid.new()
UpgradeHandler._queueConnections = Maid.new()

function UpgradeHandler:_createTroop(troop)
	local troop2 = troopHandler.new(troop)
	local v4 = Maid.new()
	local towerByModel = TowerReplicator.getTowerByModel(troop)
	UpgradeHandler._entityCache[troop2] = towerByModel

	if not USE_OWNER_ABILITY_STATE then
		local abilityDataReplicator = towerByModel.AbilityDataReplicator

		for k, v5 in abilityDataReplicator:GetAllStates() do
			AbilityAmmoStore.update(k .. towerByModel.Replicator:Get("UID"), {
				ammo = v5.Ammo,
				maxAmmo = v5.MaxAmmo,
				interval = v5.Interval,
				startTick = v5.StartTick,
				syncPoint = v5.SyncPoint
			})
		end

		v4:Mark(function()
			for k, _ in abilityDataReplicator:GetAllStates() do
				AbilityAmmoStore.remove(k .. towerByModel.Replicator:Get("UID"))
			end
		end)

		v4:Mark(abilityDataReplicator.Changed:Connect(function(p, data)
			AbilityAmmoStore.update(p .. towerByModel.Replicator:Get("UID"), {
				ammo = data.Ammo,
				maxAmmo = data.MaxAmmo,
				interval = data.Interval,
				startTick = data.StartTick,
				syncPoint = data.SyncPoint
			})
		end))
	end

	if troop2:isParent() and towerByModel.TowerName == "DJ Booth" then
		_G.Music:Enable()

		troop2:onUpdate("Removed", function()
			_G.Music:Disable()
		end)

		_G.Troop = troop
		_G.TroopEntity = towerByModel
	end

	v4:Mark(troop.AncestryChanged:Connect(function()
		if not troop:IsDescendantOf(workspace) then
			v4:Sweep()
		end
	end))

	UpgradeHandler._troopConnections:Mark(troop2)

	return troop2
end

local function debounce(fn) -- 4 equivalent calls inferred from this helper
	local flag = false

	return function(...)
		if flag then
			return
		end

		flag = true

		local success, result = pcall(fn, ...)

		if not success then
			warn("Error:", result)
		end

		flag = false
	end
end

function UpgradeHandler:_getTroop(p)
	return self._troopCache[p] or self:_createTroop(p)
end

function UpgradeHandler:selectTroop(instance)
	if
		CrosshairStore.getState().enabled
		or instance and instance:GetAttribute("Ignore")
		or ClientAtoms.cloneTowerAtom().enabled
	then
		return
	end

	local state = UpgradesStore.getState()

	if state.model == instance then
		return
	end

	self:clearTroop()

	if state.disabled then
		return
	end

	local troop = self:_getTroop(instance)

	if not troop then
		return
	end

	local v4 = UpgradeHandler._entityCache[troop]
	local tower = troop:getValue("Name")
	local troops = Troops(tower)
	local towerDisplayName = v4 and (v4.DisplayName or v4.Replicator and v4.Replicator:Get("DisplayName"))

	if not towerDisplayName then
		if troops and troops.Properties then
			towerDisplayName = troops.Properties.DisplayName or tower
		else
			towerDisplayName = tower
		end
	end

	local v5 = {}
	local flag = false
	local flag2 = false

	local function queueUpgradeStoreUpdate(fn) -- 17 equivalent calls inferred from this helper
		if flag2 then
			return
		end

		tbl.insert(v5, fn)

		if flag then
			return
		end

		flag = true
		task.defer(function()
			flag = false

			if flag2 or UpgradesStore.getState().model ~= instance then
				v5 = {}
				return
			end

			local v6 = v5
			v5 = {}

			UpgradesStore.batch(function()
				for _, v7 in v6 do
					v7()
				end
			end)
		end)
	end

	self._troopConnections:Mark(function()
		flag2 = true
		v5 = {}
	end)

	local function fn(p, p2)
		assert(p == instance)

		Promise.try(function()
			return channel:InvokeServer("Target", "Set", {
				Troop = instance,
				Target = Enum2.TargetingMode.ToString(p2)
			})
		end):andThen(function(p3)
			if not p3 then
				return
			end

			local target = Enum2.TargetingMode[p3] or Enum2.TargetingMode.First
			troop._target = target

			UpgradesStore.updateTarget(target)
		end):await()
	end

	self._troopConnections:Mark(UpgradesStore.Target:Connect(debounce(fn))) -- inferred equivalent call

	self._troopConnections:Mark(troop:onUpdate("Timer", function(...) end))

	self._troopConnections:Mark(instance:GetAttributeChangedSignal("Ignore"):Connect(function()
		if instance:GetAttribute("Ignore") then
			self:clearTroop()
		end
	end))
	local options2

	if troops.UpgradeOptions and next(troops.UpgradeOptions) then
		options2 = tbl.deepClone(troops.UpgradeOptions)
		local options = v4.Options or {}

		for _, v6 in options2 do
			local selected = options[v6.Name]

			if selected == nil then
				selected = v6.Default
			end

			v6.Selected = selected
			v6.Default = nil
		end

		local v6 = true
		self._troopConnections:Mark(troop:listenTo("TroopOptions", function(items)
			local v7 = {}

			for k, item in items do
				v7[k] = item
			end

			if v6 ~= true then
				local function fn2()
					UpgradesStore.updateTowerOptions(v7)
				end

				queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
			end

			v6 = false
		end))

		local function fn2(troop2, name, p, p2)
			assert(troop2 == instance)

			Promise.try(function()
				local success, v7 = channel:InvokeServer("Option", "Set", {
					Troop = troop2,
					Name = name,
					Value = p
				})

				return {
					Success = success,
					Message = v7 or "Unknown error occured",
					Name = name,
					Value = p2
				}
			end):andThen(function(data)
				if not data.Success then
					Notification.Create({ Text = data.Message, Color = Color3.fromRGB(236, 0, 0) })

					return
				end

				UpgradesStore.updateTowerOptions({ [data.Name] = data.Value })
			end):await()
		end

		self._troopConnections:Mark(UpgradesStore.UpdateOption:Connect(debounce(fn2))) -- inferred equivalent call
	else
		options2 = {}
	end

	getQueueUnits(v4.Queues)
	local targetingMode = v4.TargetingMode or Enum2.TargetingMode.First

	local updateTower = UpgradesStore.updateTower
	local v6 = {
		enabled = true,
		valid = true,
		golden = v4.GoldenPerks == true,
		model = instance,
		tower = tower,
		towerDisplayName = towerDisplayName,
		boundary = 0,
		level = v4.Upgrade or 0,
		damage = v4.TotalDamage or 0,
		cash = v4.Replicator:Get("TotalCash"),
		spent = v4.TotalSpent or 0,
		ammo = v4.Ammo or 0,
		maxAmmo = v4.MaxAmmo or 0,
		range = troop:getRange(),
		deadzone = troop:getDeadzone(),
		buildzone = troop:getBuildzone(),
		flightRange = troop:getFlightRange(),
		extraRings = ExtraRangeRings.forTowerEntity(v4, troops),
		options = options2,
		path = troop:getPath(),
		ownerName = not troop:isParent() and troop:getOwnerName(),
		target = targetingMode,
		figure8 = v4.Figure8 or false,
		locked = 0,
		globalOptionsCoolDown = 0,
		globalOptionsStart = 0,
		globalOptionsSync = 0
	}
	local locked

	if troop.troopEntity.StatusEffectRenderer then
		locked = troop.troopEntity.StatusEffectRenderer:has(Enum2.StatusEffect.Jailed) or false
	else
		locked = false
	end

	v6.locked = locked

	v6.globalOptionsCoolDown = v4.Replicator:Get("GlobalOptionCoolDown")
	v6.globalOptionsStart = v4.Replicator:Get("GlobalOptionsStart")
	v6.globalOptionsSync = v4.Replicator:Get("GlobalOptionsSync")
	updateTower(v6)

	self._troopConnections:Mark(Charm.subscribe(UpgradesStore.getState, function(p)
		if p.model ~= instance then
			flag2 = true
			v5 = {}
		end
	end))

	self._troopConnections:Mark(v4.Replicator:GetStateChangedSignal("DisplayName"):Connect(function()
		UpgradesStore.updateTowerDisplayName(getTowerDisplayName(v4, tower, troops)) -- inferred equivalent call
	end))

	local function refreshRange() -- 3 equivalent calls inferred from this helper
		local function fn2()
			local range = troop:getRange()
			local deadzone = troop:getDeadzone()
			local buildzone = troop:getBuildzone()
			local flightRange = troop:getFlightRange()

			UpgradesStore.updateZone({
				range = range,
				deadzone = deadzone,
				buildzone = buildzone,
				flightRange = flightRange,
				extraRings = ExtraRangeRings.forTowerEntity(v4, troops)
			})
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
	end

	self._troopConnections:Mark(troop:listenTo("Range", refreshRange))
	self._troopConnections:Mark(troop:listenTo("RangeBuff", refreshRange))
	self._troopConnections:Mark(troop:listenTo("ScaredBuff", refreshRange))
	self._troopConnections:Mark(GameRules.GetRuleChangedEvent("TowerRangeMultiplier"):Connect(refreshRange))

	self._troopConnections:Mark(GameState.Replicator:GetStateChangedSignal("GlobalModifiersEnabled"):Connect(refreshRange))

	if v4.Attributes then
		self._troopConnections:Mark(v4.Attributes.Changed:Connect(function(p)
			if ExtraRangeRings.dependsOnAttribute(tower, p, troops) then
				refreshRange() -- inferred equivalent call
			end
		end))
	end

	refreshRange() -- inferred equivalent call

	for _, v7 in v2 do
		self._troopConnections:Mark(troop:listenTo(v7 .. "Buff", function(p)
			local function fn2()
				UpgradesStore.updateBuff(v7, p)
			end

			queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
		end))
	end

	for _, v7 in v3 do
		self._troopConnections:Mark(troop:listenTo(v7, function(p)
			local function fn2()
				UpgradesStore.updateBuff(v7, p)
			end

			queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
		end))
	end

	if troop.troopEntity.StatusEffectRenderer then
		self._troopConnections:Mark(troop.troopEntity.StatusEffectRenderer.Changed:Connect(function(p)
			if p ~= Enum2.StatusEffect.Jailed then
				return
			end

			local has = troop.troopEntity.StatusEffectRenderer:has(Enum2.StatusEffect.Jailed)

			UpgradesStore.setLocked(has)
		end))
	end

	self._troopConnections:Mark(troop:listenTo("Path", function()
		local function fn2()
			UpgradesStore.updatePath(troop:getPath())
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
	end))

	self._troopConnections:Mark(troop:listenTo("FlightRange", function()
		local function fn2()
			UpgradesStore.updateFlightRange(troop:getFlightRange())
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
	end))

	self._troopConnections:Mark(troop:listenTo("Deadzone", function()
		local function fn2()
			UpgradesStore.updateZone({ deadzone = troop:getDeadzone() })
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
	end))

	self._troopConnections:Mark(troop:listenTo("Buildzone", function()
		local function fn2()
			UpgradesStore.updateZone({ buildzone = troop:getBuildzone() })
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
	end))

	self._hasTroop = true

	self._troopConnections:Mark(troop:listenTo("TargetingMode", function(p)
		local function fn2()
			UpgradesStore.updateTarget(p)
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
	end))

	self._troopConnections:Mark(troop:listenTo("Upgrade", function(p)
		local function fn2()
			UpgradesStore.updateLevel(p)
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
		refreshRange() -- inferred equivalent call
	end))

	self._troopConnections:Mark(troop:listenTo("TotalDamage", function(damage)
		local function fn2()
			UpgradesStore.updateStats({ damage = damage })
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
	end))

	self._troopConnections:Mark(v4.Replicator:GetStateChangedSignal("TotalCash"):Connect(function(cash)
		local function fn2()
			UpgradesStore.updateStats({ cash = cash })
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
	end))

	self._troopConnections:Mark(troop:listenTo("TotalSpent", function(spent)
		local function fn2()
			UpgradesStore.updateStats({ spent = spent })
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
	end))

	self._troopConnections:Mark(troop:listenTo("Ammo", function(ammo)
		local function fn2()
			UpgradesStore.updateStats({ ammo = ammo, maxAmmo = troop:getMaxAmmo() })
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
	end))

	self._troopConnections:Mark(troop:listenTo("MaxAmmo", function(maxAmmo)
		local function fn2()
			UpgradesStore.updateStats({ maxAmmo = maxAmmo })
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
	end))

	self._troopConnections:Mark(troop:listenTo("TargetEnemy", function(p)
		local function fn2()
			UpgradesStore.updateTargettedEnemy(p)
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
	end))

	self._troopConnections:Mark(troop:listenTo("Owner", function(_)
		local function fn2()
			UpgradesStore.updateOwner(not troop:isParent() and troop:getOwnerName())
		end

		queueUpgradeStoreUpdate(fn2) -- inferred equivalent call
	end))

	local function fn2(instance2)
		assert(instance2 == instance)

		Promise.try(function()
			return channel:InvokeServer("Sell", { Troop = instance })
		end):andThen(function(p, text)
			if p then
				Sound("New Sell"):Play()

				local humanoidRootPart = instance2:FindFirstChild("HumanoidRootPart")

				if humanoidRootPart then
					local position = humanoidRootPart.Position
					EmitterManager.Emit("SellEffect", CFrame.new(position))
				end

				self:clearTroop()
			else
				Notification.Create({ Text = text, Color = Color3.fromRGB(236, 0, 0) })

				Sound("Error"):Play(true)
			end
		end)
	end

	self._troopConnections:Mark(UpgradesStore.Sell:Connect(debounce(fn2))) -- inferred equivalent call

	local flag3 = false

	local troopConnections = self._troopConnections
	local upgrade = UpgradesStore.Upgrade
	local function fn3(p, p2, path)
		assert(p == instance)

		if flag3 then
			return
		end

		flag3 = true

		local level = UpgradesStore.getState().level
		local v7 = level + 1

		if p2 then
			task.spawn(function()
				UpgradesStore.updateLevel(v7)
			end)

			LocalPlayer.Cash.Value -= p2
		end

		Promise.try(function()
			return channel:InvokeServer("Upgrade", "Set", { Troop = instance, Path = path })
		end):andThen(function(p3, text)
			if p3 then
				Sound("New Upgrade"):Play(true)
				return
			end

			local state2 = UpgradesStore.getState()

			if p2 then
				if state2.model == p then
					local upgrade2 = v4.Replicator:Get("Upgrade")

					UpgradesStore.updateLevel(upgrade2 or level)
				end

				LocalPlayer.Cash.Value += p2
			end

			Notification.Create({ Text = text, Color = Color3.fromRGB(236, 0, 0) })

			Sound("Error"):Play(true)
		end):finally(function()
			flag3 = false
		end)
	end

	troopConnections:Mark(upgrade:Connect(debounce(fn3))) -- inferred equivalent call

	self._troopConnections:Mark(troop.troopEntity.Replicator:GetStateChangedSignal("GlobalOptionCoolDown"):Connect(function(p)
		UpgradesStore.updateGlobalOptions(p)
	end))

	self._troopConnections:Mark(troop.troopEntity.Replicator:GetStateChangedSignal("GlobalOptionsStart"):Connect(function(p)
		UpgradesStore.updateGlobalOptionsStart(p)
	end))

	self._troopConnections:Mark(troop.troopEntity.Replicator:GetStateChangedSignal("GlobalOptionsSync"):Connect(function(p)
		UpgradesStore.updateGlobalOptionsSync(p)
	end))

	local queues = troop.troopEntity.Queues

	local function refreshUnits() -- 1 equivalent call inferred from this helper
		UpgradesStore.updateUnits(getQueueUnits(queues))
	end

	refreshUnits() -- inferred equivalent call
	self._troopConnections:Mark(queues.Changed:Connect(refreshUnits))

	return true
end

function UpgradeHandler:hasTroop()
	return self._hasTroop
end

function UpgradeHandler.getTroopModel(_)
	return UpgradesStore.getState().model
end

function UpgradeHandler:clearTroop(): boolean
	local hasTroop = self._hasTroop

	self._troopConnections:Sweep()
	self._hasTroop = false

	if hasTroop then
		UpgradesStore.reset()
	end

	return true
end

AbilitiesStore.UseAbility:Connect(function(troop, name: string)
	if ClientAtoms.cloneTowerAtom().blockOtherAbilities == true then
		Notification.Create({
			Text = "Finish or cancel reposition before using another ability.",
			Color = Color3.fromRGB(236, 0, 0)
		})

		return
	end

	if LockedAbilitiesStore.getState()[name] then
		Notification.Create({
			Text = `{name} is currently locked!`,
			Color = Color3.fromRGB(236, 0, 0)
		})

		return
	end

	local towerByModel = TowerReplicator.getTowerByModel(troop)

	if not towerByModel then
		return
	end

	local abilityCallback = towerByModel.AbilityCallbacks[name]
	local v4

	if abilityCallback and not towerByModel.Replicator:Get("DisabledAbilities")[name] then
		v4 = abilityCallback(towerByModel)

		if v4 == false then
			return
		end
	else
		v4 = {}
	end

	channel:InvokeServer("Abilities", "Activate", { Name = name, Troop = troop, Data = v4 })
end)

return UpgradeHandler