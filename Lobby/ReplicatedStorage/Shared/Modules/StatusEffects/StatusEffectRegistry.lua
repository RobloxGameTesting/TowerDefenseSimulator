require(script.Parent.Parent.Parent.Types.StatusEffects)

local StatusEffectRegistry = {}

local all = {}
local v = {}

local v2 = {}

local function indexTags(list)
	if list.tags then
		for _, tag in list.tags do
			if not v[tag] then
				v[tag] = {}
			end

			v[tag][list.name] = true
		end
	end

	if list.immuneTo then
		for _, v3 in list.immuneTo do
			if not v2[v3] then
				v2[v3] = {}
			end

			v2[v3][list.name] = true
		end
	end
end

function StatusEffectRegistry.register(list)
	assert(list.name, "StatusEffectDefinition must have a name")
	assert(not all[list.name], `StatusEffect "{list.name}" is already registered`)

	all[list.name] = table.freeze(list)
	indexTags(list)
end

function StatusEffectRegistry.registerAll(items)
	for _, item in items do
		if not all[item.name] then
			StatusEffectRegistry.register(item)
		end
	end
end

function StatusEffectRegistry.get(p: string)
	return all[p]
end

function StatusEffectRegistry.getAll()
	return all
end

function StatusEffectRegistry.has(p: string): boolean
	return all[p] ~= nil
end

function StatusEffectRegistry.hasTag(p: string, p2: string): boolean
	local v3 = all[p]

	if not (v3 and v3.tags) then
		return false
	end

	for _, tag in v3.tags do
		if tag == p2 then
			return true
		end
	end

	return false
end

function StatusEffectRegistry.getByTag(p: string)
	local v3 = v[p]

	if not v3 then
		return {}
	end

	local result = {}

	for k in v3 do
		table.insert(result, k)
	end

	return result
end

function StatusEffectRegistry.getImmunityEffects(p: string)
	local v3 = v2[p]

	if not v3 then
		return {}
	end

	local result = {}

	for k in v3 do
		table.insert(result, k)
	end

	return result
end

return StatusEffectRegistry