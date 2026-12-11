local RunService = game:GetService("RunService")

local function setHeldSpikeVisible(weapon, childName: string, flag: boolean)
	local folder = weapon:FindFirstChild(childName)

	if not folder then
		return
	end

	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") or part:FindFirstAncestor("VFX") then
			continue
		end

		part.Transparency = flag and not part:GetAttribute("AlwaysInvisible") and 0 or 1
	end
end

return {
	function(_, _, _) end,
	function(instance, _, p)
		if RunService:IsClient() then
			local weapon = instance:FindFirstChild("Weapon")

			if weapon and not p.Replicator then
				setHeldSpikeVisible(weapon, "SingleSpike", false)
				setHeldSpikeVisible(weapon, "QuadSpike", true)
			end
		end
	end,
	function(_, _, _) end,
	function(_, _, _) end
}