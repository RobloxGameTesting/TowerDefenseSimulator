local PURSUIT = {}
PURSUIT.Reward = "Pursuit Tower"
PURSUIT.Badge = 2124477838

function PURSUIT.Check(p)
	local data = p.Data

	if data then
		local inventory = data.Inventory

		local troops = inventory and inventory.Troops

		if troops then
			return not troops.Pursuit
		end
	end
end

function PURSUIT.Claim(_) end

return PURSUIT