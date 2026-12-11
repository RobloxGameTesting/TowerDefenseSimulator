local SandboxValidation = {
	assertUnlockedAndWhitelisted = function(data)
		local category = data.category
		local item = data.item
		local whitelist = data.whitelist
		local hasGamepass = data.hasGamepass
		local unlocks = data.unlocks or {}

		local v = string.sub(item, #item - 6) == " Legacy"

		if v then
			item = string.sub(item, 1, #item - 7)
		end

		if not hasGamepass then
			assert(unlocks[item] == true, "Item is not unlocked")
		end

		if whitelist then
			if not unlocks[item] then
				assert(table.find(whitelist, item), "Item is not whitelisted")
			end
		else
			warn(`Category "{category}" has no whitelist fflag, please add one!`)
			error(`Category "{category}" has been temporarily disabled.`)
		end

		if category == "Enemies" then
			if v then
				assert(hasGamepass, "Legacy enemies require the sandbox gamepass")
			end
		elseif category == "Maps" then
			assert(data.mapData, "Map does not exist")

			if data.mapData.MapType == data.communityMapType then
				assert(hasGamepass, "Community maps require the sandbox gamepass")
			end
		end
	end,
	withEnemyDisplayNameAliases = function(items, callback, callback2)
		local clone = table.clone(items)

		for k, item in items do
			if item ~= true then
				continue
			end

			local v = callback(k)

			if not (typeof(v) == "string" and v ~= k and callback2(v)) then
				continue
			end

			clone[v] = true
		end

		return clone
	end,
	AllowedModifiers = table.freeze({
		"Aggro",
		"Bloated",
		"Boss",
		"ExplosionImmune",
		"Flying",
		"Ghost",
		"HealthRegen",
		"Hidden",
		"Lead",
		"MoltenCorpse",
		"Slime"
	})
}

function SandboxValidation.getEnabledModifiers(p, p2: string)
	local allowedModifiers = {}

	for _, allowedModifier in SandboxValidation.AllowedModifiers do
		if p[p2 .. allowedModifier] == true then
			table.insert(allowedModifiers, allowedModifier)
		end
	end

	return allowedModifiers
end

return SandboxValidation