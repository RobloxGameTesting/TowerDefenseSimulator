local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({})
local signal2, v2 = Charm.signal({
	Resize = "rbxassetid://100435000651666",
	Move = "rbxassetid://137339183750706"
})
local MouseCursorStore = {}
MouseCursorStore.getCursors = signal2
MouseCursorStore.getCurrent = Charm.computed(function()
	local v3 = signal()
	local v4 = signal2()

	for i = #v3, 1, -1 do
		local v5 = v4[v3[i][2]]

		if v5 then
			return v5
		end
	end

	return ""
end)

function MouseCursorStore.setCursor(p: string, p2: string?)
	v2(function(p3)
		local clone = table.clone(p3)
		clone[p] = p2
		return clone
	end)
end

function MouseCursorStore.push(p: string, p2: string)
	v(function(p3)
		local clone = table.clone(p3)
		table.insert(clone, { p, p2 })

		return clone
	end)
end

function MouseCursorStore.remove(p: string)
	v(function(p2)
		local clone = table.clone(p2)

		for k, v3 in clone do
			if v3[1] == p then
				table.remove(clone, k)
				return clone
			end
		end

		return clone
	end)
end

return MouseCursorStore