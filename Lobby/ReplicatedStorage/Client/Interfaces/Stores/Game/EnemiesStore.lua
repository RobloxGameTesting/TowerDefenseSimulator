local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({})

local EnemiesStore = {}
EnemiesStore.getState = signal

local function getEnemy(list, p)
	for i, item in ipairs(list) do
		if item.id == p then
			return item, i
		end
	end
end

function EnemiesStore.addEnemy(data)
	assert(data.id, "Enemy ID is nil")

	local clone = tbl.deepClone(signal())
	tbl.insert(clone, {
		id = data.id,
		name = data.name,
		displayName = data.displayName,
		shield = data.shield,
		health = data.health,
		maxHealth = data.maxHealth,
		team = data.team,
		compact = data.compact == true,
		visible = true,
		phase = data.phase
	})

	v(clone)
end

function EnemiesStore.setVisibility(p, visible: boolean)
	local clone = tbl.deepClone(signal())
	local v2 = nil

	for _, v3 in ipairs(clone) do
		if v3.id == p then
			v2 = v3
			break
		end
	end

	if not v2 then
		return
	end

	v2.visible = visible
	v(clone)
end

function EnemiesStore.removeEnemy(p)
	local v2 = signal()
	local v3 = nil

	for i, v4 in ipairs(v2) do
		if v4.id == p then
			v3 = i
			break
		end
	end

	if not v3 then
		return
	end

	local clone = tbl.deepClone(v2)
	tbl.remove(clone, v3)
	v(clone)
end

function EnemiesStore.updateEnemy(data)
	local clone = tbl.deepClone(signal())
	local id = data.id
	local v2 = nil

	for _, v3 in ipairs(clone) do
		if v3.id == id then
			v2 = v3
			break
		end
	end

	if not v2 then
		return
	end

	v2.health = data.health or v2.health
	v2.maxHealth = data.maxHealth or v2.maxHealth
	v2.shield = data.shield or v2.shield
	v2.phase = data.phase or 1
	v(clone)
end

return EnemiesStore