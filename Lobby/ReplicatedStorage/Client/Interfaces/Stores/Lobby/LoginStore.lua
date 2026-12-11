local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({ day = 0, claimed = -1 })
local LoginStore = {}
LoginStore.getState = signal

function LoginStore.setDay(day: number)
	local v2 = signal()

	if v2.day == day then
		return
	end

	local clone = tbl.clone(v2)
	clone.day = day
	v(clone)
end

function LoginStore.setClaimed(claimed: number)
	local v2 = signal()

	if v2.claimed == claimed then
		return
	end

	local clone = tbl.clone(v2)
	clone.claimed = claimed
	v(clone)
end

return LoginStore