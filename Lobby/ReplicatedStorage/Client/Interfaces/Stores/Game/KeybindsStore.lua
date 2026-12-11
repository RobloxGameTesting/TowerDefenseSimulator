local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({ enabled = false, inputType = "Keyboard", keybinds = {} })
local KeybindsStore = {}
KeybindsStore.getState = signal

function KeybindsStore.setInputType(value: string?)
	v((tbl.merge(signal(), {
		inputType = value or "Keyboard"
	})))
end

function KeybindsStore.setEnabled(flag: boolean?)
	v((tbl.merge(signal(), {
		enabled = flag or false
	})))
end

function KeybindsStore.setBinds(options)
	v((tbl.merge(signal(), {
		keybinds = options or {}
	})))
end

return KeybindsStore