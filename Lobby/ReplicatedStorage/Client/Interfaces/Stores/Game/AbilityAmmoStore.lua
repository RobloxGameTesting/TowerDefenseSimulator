local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({})

local AbilityAmmoStore = {}
AbilityAmmoStore.getState = signal

local function isEqual(data, data2) -- 3 equivalent calls inferred from this helper
	if data then
		if
			data.ammo == data2.ammo
			and data.maxAmmo == data2.maxAmmo
			and data.interval == data2.interval
			and data.startTick == data2.startTick
		then
			data = data.syncPoint == data2.syncPoint
		else
			data = false
		end
	end

	return data
end

local function hasTowerSuffix(value: string, list: string): boolean -- 2 equivalent calls inferred from this helper
	return string.sub(value, -#list) == list
end

local function toAmmoState(data) -- 1 equivalent call inferred from this helper
	return {
		ammo = data.Ammo,
		maxAmmo = data.MaxAmmo,
		interval = data.Interval,
		startTick = data.StartTick,
		syncPoint = data.SyncPoint
	}
end

function AbilityAmmoStore.update(p: string, data)
	local v2 = signal()

	if isEqual(v2[p], data) then -- inferred equivalent call
		return
	end

	local clone = table.clone(v2)
	clone[p] = data
	v(clone)
end

function AbilityAmmoStore.bulkUpdate(items)
	local v2 = signal()
	local payloadsById = v2

	for _, item in items do
		if isEqual(v2[item.id], item.payload) then -- inferred equivalent call
			continue
		end

		if payloadsById == v2 then
			payloadsById = table.clone(v2)
		end

		payloadsById[item.id] = item.payload
	end

	if payloadsById ~= v2 then
		v(payloadsById)
	end
end

function AbilityAmmoStore.remove(p: string)
	local v2 = signal()

	if v2[p] == nil then
		return
	end

	local clone = table.clone(v2)
	clone[p] = nil
	v(clone)
end

function AbilityAmmoStore.removeTower(p)
	local v2 = signal()
	local v3 = tostring(p)
	local v4 = v2

	for k in v2 do
		if not hasTowerSuffix(k, v3) then -- inferred equivalent call
			continue
		end

		if v4 == v2 then
			v4 = table.clone(v2)
		end

		v4[k] = nil
	end

	if v4 ~= v2 then
		v(v4)
	end
end

function AbilityAmmoStore.setTower(p, options)
	local v2 = signal()
	local v3 = tostring(p)
	local v4 = v2
	local set = {}

	for k, v5 in options or {} do
		local v6 = k .. v3
		local ammoState = toAmmoState(v5) -- inferred equivalent call
		set[v6] = true

		if isEqual(v2[v6], ammoState) then -- inferred equivalent call
			continue
		end

		if v4 == v2 then
			v4 = table.clone(v2)
		end

		v4[v6] = ammoState
	end

	for k in v2 do
		if not hasTowerSuffix(k, v3) or set[k] then -- inferred equivalent call
			continue
		end

		if v4 == v2 then
			v4 = table.clone(v2)
		end

		v4[k] = nil
	end

	if v4 ~= v2 then
		v(v4)
	end
end

return AbilityAmmoStore