local RunService = game:GetService("RunService")
local isClient = RunService:IsClient()

local function reveal(folder)
	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Transparency = 0
		elseif descendant:IsA("ParticleEmitter") then
			descendant.Enabled = true
		end
	end
end

return {
	function(p, p2)
		if not isClient then
			return
		end

		reveal(p2)
		p2.Sight.Parent = p.Weapon.Gun
	end,
	function(_, p)
		if isClient then
			reveal(p)
		end
	end,
	function(_, p)
		if isClient then
			reveal(p)
		end
	end,
	function(p, p2)
		if not isClient then
			return
		end

		reveal(p2)
		p2.Tank.Parent = p.Weapon.Gun
	end,
	function(p, p2)
		if not isClient then
			return
		end

		reveal(p2)
		p.Upgrades["2"].Accessories:Destroy()
	end,
	function(p, p2)
		if not isClient then
			return
		end

		reveal(p2)

		p.Upgrades["0"].Arm:Destroy()
		p.Upgrades["1"].Gloves:Destroy()

		local transparency = p.Weapon.Gun.Ammo.Transparency
		p.Weapon.Gun:Destroy()

		p2.Gun.Ammo.Transparency = transparency
		p2.Gun.Parent = p.Weapon
	end
}