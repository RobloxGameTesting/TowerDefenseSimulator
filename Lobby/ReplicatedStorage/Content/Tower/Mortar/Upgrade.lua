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
	function(p, folder, p2)
		if not RunService:IsClient() then
			p2.ExplosionRadius = 5

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
		p.Weapon:ClearAllChildren()
		folder.Mortar.Parent = p.Weapon

		p2.ExplosionRadius = 5
	end,
	function(_, folder, p)
		if not RunService:IsClient() then
			p.ExplosionRadius = 6

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
		p.ExplosionRadius = 6
	end,
	function(p, folder, p2)
		if not RunService:IsClient() then
			p2.ExplosionRadius = 7

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
		p.Weapon:ClearAllChildren()
		folder.Mortar.Parent = p.Weapon
	end
}