local RunService = game:GetService("RunService")

return {
	function(_, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
	end,
	function(p, folder, object)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)

		folder.Handle.Transparency = p.Weapon.Handle.Transparency
		p.Weapon.Handle:Destroy()
		folder.Handle.Parent = p.Weapon

		object:CreateProjectile()
	end,
	function(_, folder, p)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)
		else
			p.MaxBounce = 3
		end
	end,
	function(p, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
		p.Upgrades["0"].Outfit:Destroy()
	end,
	function(p, folder, object)
		if not RunService:IsClient() then
			object.MaxBounce = 7

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)

		p.Upgrades["0"].Vest:Destroy()
		p.Upgrades["4"].Outfit:Destroy()

		folder.Handle.Transparency = p.Weapon.Handle.Transparency
		p.Weapon.Handle:Destroy()
		folder.Handle.Parent = p.Weapon

		object:CreateProjectile()
	end
}