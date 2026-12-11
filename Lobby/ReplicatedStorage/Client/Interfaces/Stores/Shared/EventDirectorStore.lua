local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({ available = false, open = false })
local EventDirectorStore = {}
EventDirectorStore.getState = signal

function EventDirectorStore.setAvailable(available: boolean)
	local v2 = signal()

	if v2.available == available then
		return
	end

	local clone = table.clone(v2)
	clone.available = available
	v(clone)
end

function EventDirectorStore.setOpen(open: boolean)
	local v2 = signal()

	if v2.open == open then
		return
	end

	local clone = table.clone(v2)
	clone.open = open
	v(clone)
end

function EventDirectorStore.toggle()
	local v2 = signal()
	local clone = table.clone(v2)
	clone.open = not v2.open
	v(clone)
end

return EventDirectorStore