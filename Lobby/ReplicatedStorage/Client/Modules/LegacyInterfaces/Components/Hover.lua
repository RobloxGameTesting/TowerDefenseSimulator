local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local v = {}
local Hover = {}

function Hover.new(instance)
	if v[instance] then
		return v[instance].EnteredEvent.Event, v[instance].LeaveEvent.Event
	end

	local v2 = {
		["UIObj"] = instance,
		Maid = Maid.new(),
		EnteredEvent = instance.MouseEnter,
		LeaveEvent = instance.MouseLeave
	}

	v2.Maid:Mark(instance.AncestryChanged:Connect(function()
		if not instance.Parent then
			v[instance] = nil
		end
	end))

	return v2.EnteredEvent, v2.LeaveEvent
end

function Hover.Remove(_, p)
	if v[p] then
		v[p].Maid:Sweep()

		v[p] = nil
	end
end

return Hover