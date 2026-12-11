local RunService = game:GetService("RunService")

return {
	function(_, folder, p)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)
		else
			p.ReloadSpeed = 5
		end
	end,
	function(p, folder, p2)
		if not RunService:IsClient() then
			p2.PoisonDamage = 1

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)

		folder.Pack.Glass.Transparency = 0.5
		p.Upgrades["0"].Goggles:Destroy()
	end,
	function(p, folder, p2)
		if not RunService:IsClient() then
			p2.Burst = 6

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)

		p.Weapon.Gun:Destroy()

		folder.Gun.Parent = p.Weapon
		p2.Burst = 6
	end,
	function(p, folder, p2)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)

			p.Upgrades["2"].Mask:Destroy()

			p.Weapon.Gun:Destroy()
			folder.Gun.Parent = p.Weapon

			p2.Burst = 10
		else
			p2.Burst = 10
			p2.PoisonLength = 4
		end
	end
}