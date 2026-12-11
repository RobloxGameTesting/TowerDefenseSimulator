local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal(true)
local signal2, v2 = Charm.signal(true)
local NametagStore = {}
NametagStore.getEnabled = signal
NametagStore.getSettingEnabled = signal2

function NametagStore.getVisible()
	return signal() and signal2()
end

function NametagStore.setEnabled(flag: boolean)
	if signal() == flag then
		return
	end

	v(flag)
end

function NametagStore.setSettingEnabled(flag: boolean)
	if signal2() == flag then
		return
	end

	v2(flag)
end

return NametagStore