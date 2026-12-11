local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({})

local ModifiersStore = {}
ModifiersStore.getState = signal

local function valuesEqual(p, p2) -- 1 equivalent call inferred from this helper
	if p == p2 then
		return true
	end

	if typeof(p) == "table" and typeof(p2) == "table" then
		return tbl.deepCompare(p, p2)
	end

	return false
end

function ModifiersStore.add(p)
	local clone = tbl.deepClone(signal())

	for i = 1, #clone do
		if clone[i].Name == p.Name then
			if valuesEqual(clone[i], p) then -- inferred equivalent call
				return
			end

			clone[i] = p
			v(clone)
			return
		end
	end

	tbl.insert(clone, p)
	v(clone)
end

function ModifiersStore.update(p: string, items)
	local clone = tbl.deepClone(signal())

	for i = 1, #clone do
		if clone[i].Name == p then
			local v2 = false

			for k, item in pairs(items) do
				if clone[i][k] == item then
					continue
				end

				clone[i][k] = item
				v2 = true
			end

			if not v2 then
				break
			end

			v(clone)
			break
		end
	end
end

function ModifiersStore.remove(p)
	local clone = tbl.deepClone(signal())

	for i = #clone, 1, -1 do
		if clone[i].Name == p.Name then
			tbl.remove(clone, i)
			v(clone)
			break
		end
	end
end

return ModifiersStore