local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({ visible = false, position = Vector3.new(0, 0, 0), size = 4 })
local PathCursorStore = {}
PathCursorStore.getState = signal

function PathCursorStore.setPosition(position: Vector3)
	local v2 = signal()

	if v2.position == position then
		return
	end

	local clone = tbl.clone(v2)
	clone.position = position
	v(clone)
end

function PathCursorStore.setSize(size: number)
	local v2 = signal()

	if v2.size == size then
		return
	end

	local clone = tbl.clone(v2)
	clone.size = size
	v(clone)
end

function PathCursorStore.setVisible(visible: boolean)
	local v2 = signal()

	if v2.visible == visible then
		return
	end

	local clone = tbl.clone(v2)
	clone.visible = visible
	v(clone)
end

return PathCursorStore