local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({ enabled = false, reloading = false, maxAmmo = 0, ammo = 0 })
local TowerAmmoStore = {}
TowerAmmoStore.getState = signal

function TowerAmmoStore.setEnabled(flag: boolean?)
	v((tbl.merge(signal(), {
		enabled = flag or false
	})))
end

function TowerAmmoStore.setMaxAmmo(value: number?)
	v((tbl.merge(signal(), {
		maxAmmo = value or 0
	})))
end

function TowerAmmoStore.setAmmo(value: number?)
	v((tbl.merge(signal(), {
		ammo = value or 0
	})))
end

function TowerAmmoStore.setReloading(flag: boolean?)
	v((tbl.merge(signal(), {
		reloading = flag or false
	})))
end

return TowerAmmoStore