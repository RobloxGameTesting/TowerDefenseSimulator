local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({ batteries = nil, spinWheelShown = false })

local function setStateKey(p: string, p2) -- 2 equivalent calls inferred from this helper
	local v2 = signal()

	if v2[p] == p2 then
		return
	end

	local clone = table.clone(v2)
	clone[p] = p2
	v(clone)
end

local HotbarCurrencyStore = {}
HotbarCurrencyStore.getState = signal

function HotbarCurrencyStore.getBatteries()
	return signal().batteries
end

function HotbarCurrencyStore.getSpinWheelShown()
	return signal().spinWheelShown
end

function HotbarCurrencyStore.setBatteries(p: number?)
	setStateKey("batteries", p) -- inferred equivalent call
end

function HotbarCurrencyStore.setSpinWheelShown(flag: boolean)
	setStateKey("spinWheelShown", flag) -- inferred equivalent call
end

return HotbarCurrencyStore