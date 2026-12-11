local function getStorageParent() -- 1 equivalent call inferred from this helper
	return workspace.CurrentCamera or workspace
end

local class = {}
class.__index = class

local v = {}

local function applyProjectilePartDefaults(p) -- 2 equivalent calls inferred from this helper
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
end

local function prepareClone(instance)
	local clone = instance:Clone()
	applyProjectilePartDefaults(clone) -- inferred equivalent call
	local v2 = {
		parts = {
			{ part = clone, transparency = clone.Transparency }
		},
		trails = {},
		effects = {}
	}

	for _, descendant in clone:GetDescendants() do
		if descendant:IsA("Weld") or descendant:IsA("WeldConstraint") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			applyProjectilePartDefaults(descendant) -- inferred equivalent call
			table.insert(v2.parts, { part = descendant, transparency = descendant.Transparency })
		elseif descendant:IsA("Trail") then
			descendant.Enabled = false
			table.insert(v2.trails, descendant)
			table.insert(v2.effects, descendant)
		elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") then
			descendant.Enabled = false
			table.insert(v2.effects, descendant)
		end
	end

	return clone, v2
end

local function setEffectsEnabled(p, enabled: boolean) -- 2 equivalent calls inferred from this helper
	for _, effect in p.effects do
		effect.Enabled = enabled
	end
end

local function showPart(p) -- 1 equivalent call inferred from this helper
	for _, part in p.parts do
		part.part.Transparency = part.transparency
	end
end

local function hidePart(p) -- 2 equivalent calls inferred from this helper
	setEffectsEnabled(p, false) -- inferred equivalent call

	for _, part in p.parts do
		part.part.Transparency = 1
	end
end

function class:take()
	local v2

	if #self._available > 0 then
		v2 = table.remove(self._available)
	else
		local v3
		v2, v3 = prepareClone(self._template)
		self._data[v2] = v3
	end

	local v3 = self._data[v2]
	showPart(v3) -- inferred equivalent call
	v2.Parent = getStorageParent() -- inferred equivalent call

	for _, trail in v3.trails do
		trail.Enabled = true
	end

	return v2
end

function class:enableEffects(p)
	local v2 = self._data[p]

	if not v2 then
		return
	end

	setEffectsEnabled(v2, true) -- inferred equivalent call
end

function class:hide(p)
	local v2 = self._data[p]

	if not v2 then
		p.Transparency = 1
		return
	end

	hidePart(v2) -- inferred equivalent call
end

function class:release(p)
	self:hide(p)
	p.Parent = nil
	table.insert(self._available, p)
end

return {
	get = function(template, value: number?)
		if v[template] then
			return v[template]
		end

		local self = setmetatable({ _template = template, _available = {}, _data = {}, _size = 0 }, class)

		local size = value or 4

		for _ = 1, size do
			local v2, v3 = prepareClone(template)
			self._data[v2] = v3
			hidePart(v3) -- inferred equivalent call
			v2.Parent = nil
			table.insert(self._available, v2)
		end

		self._size = size

		v[template] = self
		return self
	end
}