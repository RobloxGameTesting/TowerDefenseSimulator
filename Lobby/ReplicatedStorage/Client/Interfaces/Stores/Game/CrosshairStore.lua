local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = { spread = 5, enabled = false, forcedModel = false }

local signal, v2 = Charm.signal(v)
local CrosshairStore = {}
CrosshairStore.getState = signal

function CrosshairStore.addSpread(p: number)
	local v3 = signal()
	v2((tbl.merge(v3, {
		spread = v3.spread + p
	})))
end

function CrosshairStore.removeSpread(p: number)
	local v3 = signal()
	local v4 = v3.spread - p
	v2((tbl.merge(v3, { spread = math.clamp(v4, v.spread, 100) })))
end

function CrosshairStore.setEnabled(enabled: boolean)
	local v3 = signal()

	if v3.enabled == enabled then
		return
	end

	v2((tbl.merge(v3, { enabled = enabled })))
end

function CrosshairStore.setForcedModel(forcedModel)
	v2((tbl.merge(signal(), { forcedModel = forcedModel })))
end

return CrosshairStore