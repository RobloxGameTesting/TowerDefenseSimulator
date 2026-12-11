local RunService = game:GetService("RunService")
local isClient = RunService:IsClient()

return {
	function(p, folder, _)
		if not isClient then
			return
		end

		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end

		folder.Sight.Parent = p.Weapon.Gun
	end,
	function(_, folder, _)
		if not isClient then
			return
		end

		for _, descendant in folder:GetDescendants() do
			if descendant:IsA("BasePart") then
				descendant.Transparency = 0
			elseif descendant:IsA("ParticleEmitter") then
				descendant.Enabled = true
			end
		end
	end,
	function(_, folder, _)
		if not isClient then
			return
		end

		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end
	end,
	function(p, folder, _)
		if not isClient then
			return
		end

		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end

		folder.Tank.Parent = p.Weapon.Gun
	end,
	function(p, folder, _)
		if not isClient then
			return
		end

		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end

		p.Upgrades["2"].Accessories:Destroy()
	end,
	function(p, folder, _)
		if not isClient then
			return
		end

		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end

		p.Upgrades["0"].Arm:Destroy()
		p.Upgrades["1"].Gloves:Destroy()

		local transparency = p.Weapon.Gun.Ammo.Transparency
		p.Weapon.Gun:Destroy()

		folder.Gun.Ammo.Transparency = transparency
		folder.Gun.Parent = p.Weapon
	end
}