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
	function(p, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
		p.Head.face.Transparency = 1
	end,
	function(p, folder, p2)
		if not RunService:IsClient() then
			p2.DefenseMelt = 5

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
		p.Weapon.Gun.Handle.Start.FrostBurn.Enabled = true
	end,
	function(p, folder, p2)
		if not RunService:IsClient() then
			p2.MaxTime = 0.8

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
		p.Weapon.Gun:Destroy()
		folder.Gun.Handle2.Start.FrostBurn.Enabled = true
		folder.Gun.Parent = p.Weapon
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
		p.Upgrades["1"].Backpack.Transparency = 1
		p.Upgrades["2"].Goggles.Transparency = 1
		p.Upgrades["2"].Headphones.Transparency = 1
	end
}