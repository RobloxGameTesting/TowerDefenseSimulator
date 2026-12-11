local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)
local TimeFieldImmuneVisuals = {}

function TimeFieldImmuneVisuals.onAdded(p)
	TimeField.setStatusImmunity(p.Model, true)
	return p.Model
end

function TimeFieldImmuneVisuals.onRemoved(_, _, p)
	TimeField.setStatusImmunity(p, false)
end

return TimeFieldImmuneVisuals