local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = {}

for k, binds in {
	[Enum2.Hotkey.Ability] = { Enum.KeyCode.E },
	[Enum2.Hotkey.Upgrade] = { Enum.KeyCode.F },
	[Enum2.Hotkey.Sell] = { Enum.KeyCode.U }
} do
	v[k] = {
		name = Enum2.Hotkey.ToString(k),
		callbacks = {},
		binds = binds,
		type = k,
		pressed = false
	}
end

local signal, v2 = Charm.signal(v)
local KeybindStore = {}
KeybindStore.getState = signal

function KeybindStore.registerKeybind(p, binds)
	local v3 = signal()
	local clone = tbl.deepClone(v3)

	clone[p] = {
		name = Enum2.Hotkey.ToString(p),
		callbacks = {},
		binds = binds,
		type = p,
		pressed = false
	}

	v2(clone)
end

function KeybindStore.registerCallback(p, callback)
	local v3 = signal()
	assert(v3[p], "Keybind " .. Enum2.Hotkey.ToString(p) .. " does not exist")

	local clone = tbl.deepClone(v3)
	tbl.insert(clone[p].callbacks, callback)
	v2(clone)
end

function KeybindStore.unregisterCallback(p, callback)
	local v3 = signal()
	assert(v3[p], "Keybind " .. Enum2.Hotkey.ToString(p) .. " does not exist")

	local clone = tbl.deepClone(v3)
	local callbacks = clone[p].callbacks
	local v4 = tbl.find(callbacks, callback)

	if v4 then
		tbl.remove(callbacks, v4)
	end

	v2(clone)
end

function KeybindStore.updateBinding(p, binds)
	local v3 = signal()
	assert(v3[p], "Keybind " .. Enum2.Hotkey.ToString(p) .. " does not exist")

	local clone = tbl.deepClone(v3)
	clone[p].binds = binds
	v2(clone)
end

function KeybindStore.updateBindings(items)
	local v3 = signal()
	local clone = tbl.deepClone(v3)

	for k, item in pairs(items) do
		local v4 = clone[k]
		assert(v4, "Keybind " .. Enum2.Hotkey.ToString(k) .. " does not exist")

		v4.binds = item
	end

	v2(clone)
end

return KeybindStore