local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({ binds = {} })
local ToolTipKeybindStore = {}
ToolTipKeybindStore.getState = signal

function ToolTipKeybindStore.addBinds(binds)
	local v2 = signal()

	if v2.binds == binds then
		return
	end

	local clone = table.clone(v2)
	clone.binds = binds
	v(clone)
end

function ToolTipKeybindStore.removeBind(p)
	local v2 = signal()

	if v2.binds[p] == nil then
		return
	end

	local clone = table.clone(v2.binds)
	clone[p] = nil

	local clone2 = table.clone(v2)
	clone2.binds = clone
	v(clone2)
end

function ToolTipKeybindStore.reset()
	if next(signal().binds) == nil then
		return
	end

	v({ binds = {} })
end

return ToolTipKeybindStore