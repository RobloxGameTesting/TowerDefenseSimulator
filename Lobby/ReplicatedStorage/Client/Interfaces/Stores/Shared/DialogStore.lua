local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({})

local DialogStore = {
	["getState"] = signal,
	getCurrent = function()
		return signal()[1]
	end,
	add = function(p, flag: boolean?)
		local clone = tbl.clone(p)
		clone.id = clone.id or HttpService:GenerateGUID(false)
		clone.skipLast = nil

		local clone2 = tbl.clone(signal())

		if p.skipLast then
			tbl.remove(clone2, 1)
		end

		if flag then
			tbl.insert(clone2, 1, clone)
		else
			tbl.insert(clone2, clone)
		end

		v(clone2)

		return clone.id
	end,
	remove = function(p: string?)
		if not p then
			return
		end

		local v2 = signal()
		local clone = nil

		for k, v3 in v2 do
			if v3.id == p then
				clone = tbl.clone(v2)
				tbl.remove(clone, k)
				break
			end
		end

		if clone then
			v(clone)
		end
	end,
	clear = function()
		if #signal() == 0 then
			return
		end

		v({})
	end,
	clearDisabled = function()
		local v2 = {}

		for _, v3 in signal() do
			if v3.OverrideSetting == true then
				tbl.insert(v2, v3)
			end
		end

		v(v2)
	end
}

function DialogStore.skip(flag: boolean?)
	local v2 = signal()

	if flag then
		DialogStore.clear()
	elseif #v2 > 0 then
		local clone = tbl.clone(v2)
		tbl.remove(clone, 1)
		v(clone)
	end
end

return DialogStore