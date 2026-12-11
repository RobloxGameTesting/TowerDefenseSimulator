local Upgrades = {}
local modules = {
	tower = require(script.TowerUpgradeMiddleware),
	unit = require(script.UnitUpgradeMiddleware)
}
local function resolveInstances(model, value: string, options)
	local v = string.split(value, ".")

	local v2 = table.remove(v, 1)
	local joined = table.concat(v, ".")
	local children = options or {}

	for _, child in model:GetChildren() do
		if child.Name ~= v2 then
			continue
		end

		if #v > 0 then
			resolveInstances(child, joined, children)
		else
			table.insert(children, child)
		end
	end

	return children
end

function Upgrades.upgrade(data, p: number, p2: string?)
	local model = data.Model
	local upgradesModule = model:FindFirstChild("UpgradesModule")
	assert(upgradesModule, "Could not find \"UpgradesModule\" for " .. tostring(data))

	local v = modules[p2]

	if v then
		v:RunHooks(data, data.Name, v.Boundedness.Inbound, p)
	end

	local path = data.Path
	local v2

	if path and path > 0 then
		v2 = `{p}{string.char(96 + path)}`
	end

	local upgrades = model.Upgrades

	local folder = v2 and upgrades:FindFirstChild((tostring(v2))) or upgrades:FindFirstChild((tostring(p)))

	local module = require(upgradesModule)
	local deletions = module.Deletions or {}
	local transparency = module.Transparency or {}
	local weapons = module.Weapons or {}

	local v3 = v2 and transparency[v2] or transparency[p]
	local v4 = v2 and deletions[v2] or deletions[p]
	local v5 = v2 and weapons[v2] or weapons[p]

	if v3 then
		local set = {}

		for k, transparency2 in v3 do
			for _, folder2 in resolveInstances(model, k) do
				if folder2:IsA("BasePart") or folder2:IsA("Decal") then
					folder2.Transparency = transparency2
					set[folder2] = true
				end

				for _, part in folder2:GetDescendants() do
					if
						not (part:IsA("BasePart") or folder2:IsA("Decal"))
						or (set[part] or part:GetAttribute("IgnoreTransparency"))
					then
						continue
					end

					part.Transparency = transparency2
					set[part] = true
				end
			end
		end

		if folder then
			for _, descendant in folder:GetDescendants() do
				if
					not (descendant:IsA("BasePart") or descendant:IsA("Decal"))
					or (descendant.Transparency < 1 or set[descendant] or descendant:GetAttribute("IgnoreTransparency"))
				then
					continue
				end

				descendant.Transparency = 0
				set[descendant] = true
			end
		end
	end

	if v4 then
		for k in v4 do
			for _, v6 in resolveInstances(model, k) do
				v6:Destroy()
			end
		end
	end

	if v5 then
		local v6 = type(v5) ~= "table" and { v5 } or v5

		local weapon = model:FindFirstChild("Weapon")

		for _, v7 in v6 do
			local v8 = resolveInstances(model, v7)[1]
			local name = v8 and v8.Name:lower() or ""

			if v8 then
				if weapon then
					for _, child in weapon:GetChildren() do
						if child.Name:lower() == name then
							child:Destroy()
						end
					end

					v8.Parent = weapon
				end
			else
				warn(`Could not find weapon "{v5}" for tower "{model.Name}"`)
			end
		end
	end

	if folder then
		for _, descendant in folder:GetDescendants() do
			if not (descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Light") or descendant:IsA("Trail")) then
				continue
			end

			descendant.Enabled = true
		end
	end

	if v then
		v:RunHooks(data, data.Name, v.Boundedness.Outbound, p)
	end
end

return Upgrades