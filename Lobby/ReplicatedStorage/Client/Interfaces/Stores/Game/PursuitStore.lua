local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({ visible = false, model = nil })
local PursuitStore = {}
PursuitStore.getState = signal

function PursuitStore.setVisible(visible: boolean)
	local clone = tbl.clone(signal())
	clone.visible = visible
	v(clone)
end

function PursuitStore.setModel(model)
	local clone = tbl.clone(signal())
	clone.model = model
	v(clone)
end

return PursuitStore