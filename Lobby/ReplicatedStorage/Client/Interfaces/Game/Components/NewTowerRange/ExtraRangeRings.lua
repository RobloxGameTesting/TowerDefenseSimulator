local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)

local function toNumber(value) -- 2 equivalent calls inferred from this helper
	return if typeof(value) == "number" then value else 0
end

local function getTowerName(data) -- 1 equivalent call inferred from this helper
	if not data then
		return nil
	end

	local replicator = data.Replicator
	local name = replicator and replicator:Get("Name")

	return data.Name or data.TowerName or name
end

local function getAssetData(p: string?, p2) -- 5 equivalent calls inferred from this helper
	if p2 or not p then
		return p2
	end

	return Troops(p)
end

local function getDefinitions(p: string?, p2)
	p2 = getAssetData(p, p2) -- inferred equivalent call
	local properties = p2 and p2.Properties

	return properties and properties.RangeRings or {}
end

local function readAttributes(p) -- 2 equivalent calls inferred from this helper
	return p and p.Attributes
end

local function hasStatusEffect(p, p2: string) -- 1 equivalent call inferred from this helper
	local statusEffectRenderer = p and p.StatusEffectRenderer
	return statusEffectRenderer and statusEffectRenderer:has(p2) or false
end

local function hasBlockedStatusEffect(data, p): boolean
	local statusEffectRenderer = data and data.StatusEffectRenderer

	if
		p.BlockedStatusTag
		and statusEffectRenderer
		and statusEffectRenderer.hasAnyWithTag
		and statusEffectRenderer:hasAnyWithTag(p.BlockedStatusTag)
	then
		return true
	end

	for _, v in p.BlockedStatusEffects or {} do
		if hasStatusEffect(data, v) then -- inferred equivalent call
			return true
		end
	end

	return false
end

local function readDefinitionRadius(p, p2) -- 3 equivalent calls inferred from this helper
	if p.Radius then
		return toNumber(p.Radius) -- inferred equivalent call
	else
		if not p.Attribute then
			return 0
		end

		local selected = p2 and p2[p.Attribute]
		return toNumber(selected) -- inferred equivalent call
	end
end

local function readPlacementRadius(data, p)
	if data.ShowOnPlacement == false then
		return 0
	end

	local default = p and p.Stats and p.Stats.Default
	local defaults = default and default.Defaults
	local definitionRadius = readDefinitionRadius(data, readAttributes(defaults)) -- inferred equivalent call

	if definitionRadius <= 0 and data.PlacementUpgrade then
		local v = default and default.Upgrades and default.Upgrades[data.PlacementUpgrade]
		local stats = v and v.Stats
		definitionRadius = readDefinitionRadius(data, readAttributes(stats)) -- inferred equivalent call
	end

	if not (definitionRadius <= 0) then
		return definitionRadius
	end

	local placementFallback = data.PlacementFallback

	if typeof(placementFallback) == "number" then
		return placementFallback
	end

	return 0
end

local function createRing(data, radius: number)
	if radius <= 0 then
		return nil
	end

	return {
		Key = data.Key,
		Color = data.Color,
		DisableFill = data.DisableFill,
		FillTransparency = data.FillTransparency,
		LineOffset = data.LineOffset,
		LineSize = data.LineSize,
		LineTransparency = data.LineTransparency,
		Radius = radius,
		ShowWhenInvalid = data.ShowWhenInvalid,
		ZIndex = data.ZIndex
	}
end

local function resolveRings(p: string?, p2, fn)
	local rings = {}
	p2 = getAssetData(p, p2) -- inferred equivalent call
	local properties = p2 and p2.Properties

	for k, v in properties and properties.RangeRings or {} do
		local ring = createRing(v, fn(v))

		if not ring then
			continue
		end

		if not ring.Key then
			ring.Key = `Ring{k}`
		end

		table.insert(rings, ring)
	end

	return rings
end

local ExtraRangeRings = {}

function ExtraRangeRings.forPlacement(p: string, p2)
	p2 = getAssetData(p, p2) -- inferred equivalent call
	return resolveRings(p, p2, function(p3)
		return readPlacementRadius(p3, p2)
	end)
end

function ExtraRangeRings.forTowerEntity(data, p)
	local towerName = getTowerName(data) -- inferred equivalent call
	local attributes = data and data.Stats and data.Stats.Attributes
	p = getAssetData(towerName, p) -- inferred equivalent call
	return resolveRings(towerName, p, function(p2)
		if hasBlockedStatusEffect(data, p2) then
			return 0
		end

		return readDefinitionRadius(p2, attributes) -- inferred equivalent call
	end)
end

function ExtraRangeRings.dependsOnAttribute(p: string?, p2: string, p3): boolean
	p3 = getAssetData(p, p3) -- inferred equivalent call
	local properties = p3 and p3.Properties

	for _, v in properties and properties.RangeRings or {} do
		if v.Attribute == p2 then
			return true
		end
	end

	return false
end

return ExtraRangeRings