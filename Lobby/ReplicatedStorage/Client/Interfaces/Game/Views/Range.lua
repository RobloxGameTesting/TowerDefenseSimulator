local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewTowerRange = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewTowerRange)

local ReplicatedTowerRange = require(ReplicatedStorage.Client.Interfaces.Game.Components.ReplicatedTowerRange)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)

local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local SettingsStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SettingsStore)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useInGameTowers = require(ReplicatedStorage.Client.Interfaces.Hooks.useInGameTowers)
local useUnits = require(ReplicatedStorage.Client.Interfaces.Hooks.useUnits)
local useUserSetting = require(ReplicatedStorage.Client.Interfaces.Hooks.useUserSetting)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useMemo = React.useMemo

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)

local v = {}

local function isRangeTarget(instance) -- 16 equivalent calls inferred from this helper
	return typeof(instance) == "Instance" and (instance:IsA("BasePart") or instance:IsA("Attachment"))
end

local function addWatchField(p, value) -- 4 equivalent calls inferred from this helper
	if typeof(value) == "string" then
		p[value] = true
	end
end

local function getRangeProviderTowerFields(rangeProviderRingConfigs)
	if next(rangeProviderRingConfigs) == nil then
		return nil
	end

	local attributes = {}

	for _, item in rangeProviderRingConfigs do
		addWatchField(attributes, item.Attribute) -- inferred equivalent call
		addWatchField(attributes, item.ProviderAttribute) -- inferred equivalent call
		addWatchField(attributes, item.ProviderProximityAttribute) -- inferred equivalent call
		addWatchField(attributes, item.ProviderProximityProviderAttribute) -- inferred equivalent call
	end

	local v2 = {
		Range = true,
		RangeBuff = true,
		ScaredBuff = true,
		StatusEffects = true,
		Upgrade = true
	}

	if next(attributes) ~= nil then
		v2.Attributes = attributes
	end

	return v2
end

local function getRangeTarget(instance)
	local heightOffset = instance:FindFirstChild("HeightOffset")

	if isRangeTarget(heightOffset) then -- inferred equivalent call
		return heightOffset
	end

	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return nil
	end

	local heightOffset2 = primaryPart:FindFirstChild("HeightOffset")

	if isRangeTarget(heightOffset2) then -- inferred equivalent call
		return heightOffset2
	end

	return primaryPart
end

local function getRangeTargetPosition(instance) -- 3 equivalent calls inferred from this helper
	if instance:IsA("Attachment") then
		return instance.WorldPosition
	end

	return if instance:IsA("BasePart") then instance.Position else nil
end

local function getTowerPosition(p)
	local model = p and p.Model

	if not (model and model.Parent) then
		return nil
	end

	local v2 = model:FindFirstChild("HeightOffset")

	if not isRangeTarget(v2) then -- inferred equivalent call
		v2 = model.PrimaryPart

		if v2 then
			local heightOffset = v2:FindFirstChild("HeightOffset")

			if isRangeTarget(heightOffset) then -- inferred equivalent call
				v2 = heightOffset
			end
		else
			v2 = nil
		end
	end

	if v2 then
		return getRangeTargetPosition(v2) or model:GetPivot().Position -- inferred equivalent call
	end

	return model:GetPivot().Position
end

local function planarDistanceSquared(vector3: Vector3, vector3_2: Vector3) -- 1 equivalent call inferred from this helper
	local v2 = vector3.X - vector3_2.X
	local v3 = vector3.Z - vector3_2.Z

	return v2 * v2 + v3 * v3
end

local function getTowerValue(p, p2: string) -- 13 equivalent calls inferred from this helper
	if not p then
		return nil
	end

	if p[p2] ~= nil then
		return p[p2]
	end

	if p.State and p.State[p2] ~= nil then
		return p.State[p2]
	end

	if p.Replicator then
		return p.Replicator:Get(p2)
	end

	return nil
end

local function getTowerUID(tower) -- 1 equivalent call inferred from this helper
	local towerValue = getTowerValue(tower, "UID") -- inferred equivalent call

	if towerValue == nil then
		return (tostring(tower))
	end

	return (tostring(towerValue))
end

local function getTowerName(p)
	local towerName = getTowerValue(p, "Name") -- inferred equivalent call

	if not towerName then
		if p then
			towerName = p.Name or p.TowerName or nil
		else
			towerName = nil
		end
	end

	return towerName
end

local function getTowerAttributes(p) -- 3 equivalent calls inferred from this helper
	local attributes = p and p.Stats and p.Stats.Attributes

	if typeof(attributes) == "table" then
		return attributes
	end

	local attributes2 = p and p.Attributes

	if typeof(attributes2) == "table" then
		return attributes2
	end

	return {}
end

local function getTowerAttackRange(object)
	if object and type(object.GetRange) == "function" then
		local success, result = pcall(function()
			return object:GetRange()
		end)

		if success and typeof(result) == "number" then
			return result
		end
	end

	local towerValue = getTowerValue(object, "Range") -- inferred equivalent call

	if typeof(towerValue) ~= "number" then
		return 0
	end

	local towerValue2 = getTowerValue(object, "RangeBuff") -- inferred equivalent call
	local towerValue3 = getTowerValue(object, "ScaredBuff") -- inferred equivalent call
	local v2 = typeof(towerValue2) ~= "number" and 0 or towerValue2
	local v3 = typeof(towerValue3) ~= "number" and 0 or towerValue3

	return towerValue + towerValue * v2 / 100 - towerValue * v3 / 100
end

local function hasStatusEffect(p, p2: string): boolean -- 4 equivalent calls inferred from this helper
	local statusEffectRenderer = p and p.StatusEffectRenderer

	if statusEffectRenderer and statusEffectRenderer.has and statusEffectRenderer:has(p2) then
		return true
	end

	local statusEffects = p and p.StatusEffects
	return typeof(statusEffects) == "table" and statusEffects[p2] ~= nil
end

local function areAllied(p, p2): boolean
	local towerValue = getTowerValue(p, "Team") -- inferred equivalent call
	local towerValue2 = getTowerValue(p2, "Team") -- inferred equivalent call

	if towerValue ~= nil or towerValue2 ~= nil then
		return towerValue == towerValue2
	end

	local towerValue3 = getTowerValue(p, "OwnerId") -- inferred equivalent call
	return towerValue3 ~= nil and towerValue3 == getTowerValue(p2, "OwnerId") -- inferred equivalent call
end

local function towerNameMatches(p: string?, providerTower): boolean -- 1 equivalent call inferred from this helper
	if providerTower == nil then
		return true
	end

	if typeof(providerTower) == "string" then
		return p == providerTower
	end

	if typeof(providerTower) ~= "table" then
		return false
	end

	for _, item in providerTower do
		if p == item then
			return true
		end
	end

	return false
end

local function attributeMatches(value, p): boolean -- 2 equivalent calls inferred from this helper
	if p ~= nil then
		return value == p
	end

	if value == true then
		return true
	elseif typeof(value) == "number" then
		return value > 0
	else
		return false
	end
end

local function statusEffectMatches(p, items): boolean
	if items == nil then
		return true
	end

	if typeof(items) == "table" then
		for _, item in items do
			if hasStatusEffect(p, item) then -- inferred equivalent call
				return true
			end
		end

		return false
	else
		local statusEffectRenderer = p and p.StatusEffectRenderer

		if statusEffectRenderer and statusEffectRenderer.has and statusEffectRenderer:has(items) then
			return true
		end

		local statusEffects = p and p.StatusEffects
		return typeof(statusEffects) == "table" and statusEffects[items] ~= nil
	end
end

local function hasAnyStatusEffect(p, items): boolean
	if items == nil then
		return false
	end

	if typeof(items) == "table" then
		for _, item in items do
			if hasStatusEffect(p, item) then -- inferred equivalent call
				return true
			end
		end

		return false
	else
		local statusEffectRenderer = p and p.StatusEffectRenderer

		if statusEffectRenderer and statusEffectRenderer.has and statusEffectRenderer:has(items) then
			return true
		end

		local statusEffects = p and p.StatusEffects
		return typeof(statusEffects) == "table" and statusEffects[items] ~= nil
	end
end

local function hasStatusEffectTag(p, p2: string?): boolean
	local statusEffectRenderer = p and p.StatusEffectRenderer

	if p2 == nil then
		return false
	end

	if
		statusEffectRenderer ~= nil
		and statusEffectRenderer.hasAnyWithTag ~= nil
		and statusEffectRenderer:hasAnyWithTag(p2)
	then
		return true
	end

	local statusEffects = p and p.StatusEffects

	if typeof(statusEffects) ~= "table" then
		return false
	end

	for _, statusEffect in statusEffects do
		if typeof(statusEffect) ~= "table" then
			continue
		end

		for _, v2 in statusEffect.tags or {} do
			if v2 == p2 then
				return true
			end
		end
	end

	return false
end

local function rangeProviderConfigIsUnlocked(p, rangeProviderRingConfig): boolean
	if
		hasAnyStatusEffect(p, rangeProviderRingConfig.BlockedStatusEffect)
		or hasAnyStatusEffect(p, rangeProviderRingConfig.BlockedStatusEffects)
		or hasStatusEffectTag(p, rangeProviderRingConfig.BlockedStatusTag)
	then
		return false
	end

	local v2

	if rangeProviderRingConfig.StatusEffect then
		v2 = true

		if hasStatusEffect(p, rangeProviderRingConfig.StatusEffect) then -- inferred equivalent call
			return true
		end
	else
		v2 = false
	end

	if rangeProviderRingConfig.Attribute then
		v2 = true

		if attributeMatches( -- inferred equivalent call
			getTowerAttributes(p)[rangeProviderRingConfig.Attribute], -- inferred equivalent call
			rangeProviderRingConfig.AttributeValue
		) then
			return true
		end
	end

	if rangeProviderRingConfig.MinUpgrade then
		v2 = true

		if (getTowerValue(p, "Upgrade") or 0) >= rangeProviderRingConfig.MinUpgrade then -- inferred equivalent call
			return true
		end
	end

	return not v2
end

local function rangeProviderConfigMatchesProvider(p, data): boolean
	local v2

	if data.ProviderStatusEffect then
		if statusEffectMatches(p, data.ProviderStatusEffect) then
			return true
		end

		v2 = true
	else
		v2 = false
	end

	if data.ProviderStatusEffects then
		if statusEffectMatches(p, data.ProviderStatusEffects) then
			return true
		end

		v2 = true
	end

	if data.ProviderAttribute then
		v2 = true

		if attributeMatches(getTowerAttributes(p)[data.ProviderAttribute], data.ProviderAttributeValue) then -- inferred equivalent call
			return true
		end
	end

	if data.ProviderMinUpgrade then
		v2 = true

		if (getTowerValue(p, "Upgrade") or 0) >= data.ProviderMinUpgrade then -- inferred equivalent call
			return true
		end
	end

	return not v2
end

local function getConfiguredProximityRange(p, p2: string?, value) -- 2 equivalent calls inferred from this helper
	if p2 then
		local v2 = getTowerAttributes(p)[p2] -- inferred equivalent call

		if typeof(v2) == "number" then
			return v2
		end
	end

	return if typeof(value) == "number" then value else 0
end

local function rangeProviderProximityMatches(p, p2, data): boolean
	local providerProximityRange = data.ProviderProximityRange
	local providerProximityAttribute = data.ProviderProximityAttribute
	local providerProximityProviderAttribute = data.ProviderProximityProviderAttribute
	local providerProximityUseSelectedRange = data.ProviderProximityUseSelectedRange == true
	local providerProximityUseProviderRange = data.ProviderProximityUseProviderRange == true

	if
		providerProximityRange == nil
		and providerProximityAttribute == nil
		and providerProximityProviderAttribute == nil
		and not (providerProximityUseSelectedRange or providerProximityUseProviderRange)
	then
		return true
	end

	local model = p and p.Model
	local v2

	if model and model.Parent then
		local v3 = model:FindFirstChild("HeightOffset")

		if not isRangeTarget(v3) then -- inferred equivalent call
			v3 = model.PrimaryPart

			if v3 then
				local heightOffset = v3:FindFirstChild("HeightOffset")

				if isRangeTarget(heightOffset) then -- inferred equivalent call
					v3 = heightOffset
				end
			else
				v3 = nil
			end
		end

		if v3 then
			v2 = getRangeTargetPosition(v3) or model:GetPivot().Position -- inferred equivalent call
		else
			v2 = model:GetPivot().Position
		end
	end

	local model2 = p2 and p2.Model
	local v3

	if model2 and model2.Parent then
		local v4 = model2:FindFirstChild("HeightOffset")

		if not isRangeTarget(v4) then -- inferred equivalent call
			v4 = model2.PrimaryPart

			if v4 then
				local heightOffset = v4:FindFirstChild("HeightOffset")

				if isRangeTarget(heightOffset) then -- inferred equivalent call
					v4 = heightOffset
				end
			else
				v4 = nil
			end
		end

		if v4 then
			v3 = getRangeTargetPosition(v4) or model2:GetPivot().Position -- inferred equivalent call
		else
			v3 = model2:GetPivot().Position
		end
	end

	if not (v2 and v3) then
		return false
	end

	local v4 = planarDistanceSquared(v2, v3) -- inferred equivalent call

	if typeof(providerProximityRange) == "number" and providerProximityRange > 0 then
		return v4 <= providerProximityRange * providerProximityRange
	end

	local configuredProximityRange = getConfiguredProximityRange( -- inferred equivalent call
		p,
		providerProximityAttribute,
		data.ProviderProximityFallback
	)

	if providerProximityUseSelectedRange then
		configuredProximityRange = math.max(configuredProximityRange, getTowerAttackRange(p))
	end

	if configuredProximityRange > 0 and v4 <= configuredProximityRange * configuredProximityRange then
		return true
	end

	local configuredProximityRange2 = getConfiguredProximityRange( -- inferred equivalent call
		p2,
		providerProximityProviderAttribute,
		data.ProviderProximityProviderFallback
	)

	if providerProximityUseProviderRange then
		configuredProximityRange2 = math.max(configuredProximityRange2, getTowerAttackRange(p2))
	end

	return configuredProximityRange2 > 0 and v4 <= configuredProximityRange2 * configuredProximityRange2
end

local function rangeProviderMatches(p, item, data): boolean
	if p == item and data.ExcludeSelf ~= false or data.AlliedOnly ~= false and not areAllied(p, item) then
		return false
	end

	local towerValue = getTowerValue(item, "Name") -- inferred equivalent call

	if not towerValue then
		if item then
			towerValue = item.Name or item.TowerName or nil
		else
			towerValue = nil
		end
	end

	if not towerNameMatches(towerValue, data.ProviderTower or data.ProviderTowers) then -- inferred equivalent call
		return false
	end

	for _, v2 in data.BlockedProviderStatusEffects or {} do
		if hasStatusEffect(item, v2) then -- inferred equivalent call
			return false
		end
	end

	if
		hasStatusEffectTag(item, data.BlockedProviderStatusTag)
		or not rangeProviderConfigMatchesProvider(item, data)
	then
		return false
	end

	if rangeProviderProximityMatches(p, item, data) then
		return true
	end

	return false
end

local function collectRangeProviderTowers(p, items, rangeProviderRingConfig)
	local rangeProviderTowers = {}

	if rangeProviderRingConfig.ProviderChain == true then
		local v2 = { [p] = true }
		local v3 = { p }
		local v4 = 1

		while v4 <= #v3 do
			local v5 = v3[v4]
			v4 += 1

			for k, item in pairs(items) do
				if v2[item] or not rangeProviderMatches(v5, item, rangeProviderRingConfig) then
					continue
				end

				v2[item] = true
				table.insert(v3, item)
				table.insert(rangeProviderTowers, { model = k, tower = item })
			end
		end

		return rangeProviderTowers
	end

	for k, item in pairs(items) do
		if rangeProviderMatches(p, item, rangeProviderRingConfig) then
			table.insert(rangeProviderTowers, { model = k, tower = item })
		end
	end

	return rangeProviderTowers
end

local function getRangeProviderRingConfigs(p) -- 1 equivalent call inferred from this helper
	local properties = p and p.Properties
	local rangeProviderRings = properties and properties.RangeProviderRings

	if typeof(rangeProviderRings) == "table" then
		return rangeProviderRings
	end

	return {}
end

local function getSavedQualityLevel(p)
	local user = p.User

	if not user then
		return
	end

	local savedQualityLevel = user.SavedQualityLevel

	if typeof(savedQualityLevel) == "EnumItem" then
		return savedQualityLevel.Value
	end

	return savedQualityLevel
end

function v.RenderTowers(p)
	local v2 = useInGameTowers()

	local quarantine = useGameStateValue("GlobalModifiersEnabled", {}).Quarantine == true

	debug.profilebegin("UIFanout_RangeTowers")
	local count = 0
	local children = {}

	for k, v3 in pairs(v2) do
		local primaryPart = k.PrimaryPart
		local uid = v3.UID

		if not primaryPart then
			continue
		end

		local target = primaryPart:FindFirstChild("HeightOffset")

		if not isRangeTarget(target) then -- inferred equivalent call
			target = primaryPart
		end

		local asset = Asset("Troops", v3.Name)

		local v4 = k:GetExtentsSize() / 2
		local boundary

		if asset then
			boundary = asset.Properties.BoundarySize or SharedGameConstants.DEFAULT_BOUNDARY_SIZE
		else
			boundary = math.max(v4.X, v4.Z) + 0.2
		end

		if quarantine then
			boundary += 10
		end

		count += 1
		children[tostring(uid or count)] = createElement(ReplicatedTowerRange, {
			Valid = false,
			ShowOnlyBoundary = true,
			isLowQuality = p.isLowQuality,
			Target = target,
			Boundary = boundary,
			Replicator = v3.Replicator
		})
	end

	debug.profileend()

	return React.createElement(React.Fragment, {}, children)
end

function v.Render()
	local children = {}
	local children2 = {}

	local v2 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.tower
	end, {})
	local model2 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.model
	end, {})
	local range = useCharmSelector(UpgradesStore.getState, function(p)
		return p.range
	end, {})
	local v3 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.boundary
	end, {})
	local v4 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.deadzone
	end, {})
	local v5 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.buildzone
	end, {})
	local v6 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.flightRange
	end, {})
	local v7 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.extraRings
	end, {})
	local valid = useCharmSelector(UpgradesStore.getState, function(p)
		return p.valid
	end, {})
	local v8 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.showBoundaries
	end, {})

	local v9 = useUnits(model2)
	local isLowQuality = useUserSetting("Low Quality Rings", false) == true
	local qualityMode = useCharmSelector(SettingsStore.getState, getSavedQualityLevel, {})
	local v10

	if v2 then
		v10 = Asset("Troops", v2)
	end

	local rangeProviderRingConfigs = getRangeProviderRingConfigs(v10) -- inferred equivalent call
	local v11 = useInGameTowers((useMemo(function()
		if model2 then
			return getRangeProviderTowerFields(rangeProviderRingConfigs)
		end

		return nil
	end, { v2, model2 })))
	local v12 = model2 and v11[model2]

	if model2 then
		local tower = model2:FindFirstChild("HeightOffset")

		if not isRangeTarget(tower) then -- inferred equivalent call
			tower = model2.PrimaryPart

			if tower then
				local heightOffset = tower:FindFirstChild("HeightOffset")

				if isRangeTarget(heightOffset) then -- inferred equivalent call
					tower = heightOffset
				end
			else
				tower = nil
			end
		end

		local flightPos = model2:FindFirstChild("FlightPos")

		if isRangeTarget(flightPos) then -- inferred equivalent call
			children.Flight = flightPos
		end

		if isRangeTarget(tower) then -- inferred equivalent call
			children.Tower = tower
		end
	end

	for k, child in pairs(children) do
		local boundary = 0
		local deadzone = 0
		local flightRange = 0
		local buildzone

		if k == "Tower" then
			if children.Flight then
				buildzone = v5
				flightRange = v6 or 0
			else
				buildzone = v5
				deadzone = v4
				boundary = v3
			end
		else
			buildzone = 0
		end

		local tower

		if k == "Tower" then
			tower = v2
		end

		local v13 = {
			Target = child,
			Tower = tower,
			Model = model2,
			Valid = valid,
			Range = range,
			Boundary = boundary,
			Deadzone = deadzone,
			Buildzone = buildzone,
			ExtraRings = nil,
			FlightRange = nil,
			isLowQuality = nil,
			QualityMode = nil
		}
		local extraRings

		if k == "Tower" then
			extraRings = v7
		end

		v13.ExtraRings = extraRings
		v13.FlightRange = flightRange
		v13.isLowQuality = isLowQuality
		v13.QualityMode = qualityMode
		children[k] = createElement(NewTowerRange, v13)
	end

	if v12 then
		for _, rangeProviderRingConfig in rangeProviderRingConfigs do
			if not rangeProviderConfigIsUnlocked(v12, rangeProviderRingConfig) then
				continue
			end

			for _, v13 in collectRangeProviderTowers(v12, v11, rangeProviderRingConfig) do
				local model = v13.model
				local tower = v13.tower
				local target = model:FindFirstChild("HeightOffset")

				if not isRangeTarget(target) then -- inferred equivalent call
					target = model.PrimaryPart

					if target then
						local heightOffset = target:FindFirstChild("HeightOffset")

						if isRangeTarget(heightOffset) then -- inferred equivalent call
							target = heightOffset
						end
					else
						target = nil
					end
				end

				if not target then
					continue
				end

				local key = rangeProviderRingConfig.Key or "Range"
				local formatted = `Provider_{key}_{getTowerUID(tower)}` -- inferred equivalent call
				local towerValue = getTowerValue(tower, "Name") -- inferred equivalent call

				if not towerValue then
					if tower then
						towerValue = tower.Name or tower.TowerName or nil
					else
						towerValue = nil
					end
				end

				children[formatted] = createElement(ReplicatedTowerRange, {
					Target = target,
					Tower = towerValue or "",
					Model = model,
					Valid = rangeProviderRingConfig.Valid == nil or rangeProviderRingConfig.Valid,
					DisableFill = rangeProviderRingConfig.DisableFill == true,
					FillTransparency = rangeProviderRingConfig.FillTransparency,
					LineOffset = rangeProviderRingConfig.LineOffset,
					LineSize = rangeProviderRingConfig.LineSize,
					LineTransparency = rangeProviderRingConfig.LineTransparency,
					BorderColor = rangeProviderRingConfig.Color or rangeProviderRingConfig.BorderColor,
					Boundary = rangeProviderRingConfig.Boundary or 0,
					Replicator = tower.Replicator,
					isLowQuality = isLowQuality,
					QualityMode = qualityMode
				})
			end
		end
	end

	for k, v13 in pairs(v9) do
		local primaryPart = v13.model.PrimaryPart

		if not primaryPart then
			continue
		end

		local node = primaryPart:FindFirstChild("Node")

		if isRangeTarget(node) then -- inferred equivalent call
			children2["Unit" .. k] = createElement(NewTowerRange, {
				Target = node,
				Valid = true,
				DisableFill = true,
				Boundary = 0,
				Range = v13.states.Range or 0,
				isLowQuality = true
			})
		end
	end

	local boundaries

	if v8 then
		boundaries = createElement(v.RenderTowers, { isLowQuality = isLowQuality })
	end

	return createElement("Folder", { Name = "TowerRings" }, {
		boundaries = boundaries,
		tower = createElement("Folder", {}, children),
		unit = createElement("Folder", {}, children2)
	})
end

return function(_)
	return ReactRoblox.createPortal({ range = createElement(v.Render) }, workspace.CurrentCamera, "range")
end