local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local signal, v = Charm.signal({})

local AbilitiesStore = { UseAbility = Signal.new() }

AbilitiesStore.getState = signal

function AbilitiesStore.addAbilities(p, items)
	local v2 = signal()
	local v3 = v2[p]
	local names = {}

	for _, item in items do
		if not v3 or v3[item.Name] == nil then
			table.insert(names, item.Name)
		end
	end

	if #names == 0 then
		return
	end

	local clone = table.clone(v2)
	local v4 = not v3 and {} or table.clone(v3)

	for _, v5 in names do
		v4[v5] = { deltaTime = 0, maxDeltaTime = 0 }
	end

	clone[p] = v4
	v(clone)
end

function AbilitiesStore.updateAbility(p, p2: string, value: number?, value2: number?)
	local deltaTime = value or 0
	local maxDeltaTime = value2 or 0
	local v2 = signal()
	local v3 = v2[p]
	local v4 = v3 and v3[p2]

	if v4 and v4.deltaTime == deltaTime and v4.maxDeltaTime == maxDeltaTime then
		return
	end

	local clone = table.clone(v2)
	local v5 = not v3 and {} or table.clone(v3)

	v5[p2] = { deltaTime = deltaTime, maxDeltaTime = maxDeltaTime }

	clone[p] = v5
	v(clone)
end

function AbilitiesStore.updateAbilities(items)
	local v2 = signal()
	local v3 = v2
	local v4 = {}

	for _, item in items do
		local deltaTime = item.deltaTime or 0
		local maxDeltaTime = item.maxDeltaTime or 0
		local v5 = v4[item.model] or v2[item.model]
		local v6 = v5 and v5[item.name]

		if not (not v6 or v6.deltaTime ~= deltaTime or v6.maxDeltaTime ~= maxDeltaTime) then
			continue
		end

		if v3 == v2 then
			v3 = table.clone(v2)
		end

		if not v4[item.model] then
			v5 = not v2[item.model] and {} or table.clone(v2[item.model])
			v4[item.model] = v5
			v3[item.model] = v5
		end

		v5[item.name] = { deltaTime = deltaTime, maxDeltaTime = maxDeltaTime }
	end

	if v3 ~= v2 then
		v(v3)
	end
end

function AbilitiesStore.removeAbility(p, p2: string)
	local v2 = signal()

	if not (v2[p] and v2[p][p2]) then
		return
	end

	local clone = table.clone(v2)
	local clone2 = table.clone(v2[p])
	clone2[p2] = nil

	if next(clone2) then
		clone[p] = clone2
	else
		clone[p] = nil
	end

	v(clone)
end

function AbilitiesStore.removeTower(p)
	local v2 = signal()

	if not v2[p] then
		return
	end

	local clone = table.clone(v2)
	clone[p] = nil
	v(clone)
end

return AbilitiesStore