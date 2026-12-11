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
	function(p, folder, p2)
		if not RunService:IsClient() then
			p2.ExplosionRadius = 3.5

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)

		p.Weapon:ClearAllChildren()
		folder.Weapon.Parent = p.Weapon
	end,
	function(p, folder, _)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)

			p.Weapon:ClearAllChildren()

			local weapon = folder:FindFirstChild("Weapon")

			if weapon then
				local shell = weapon:FindFirstChild("Shell")

				if shell then
					shell.Transparency = 1
				end

				weapon.Parent = p.Weapon
			end
		end
	end,
	function(p, folder, _)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)

			local vest = p.Upgrades["0"]:FindFirstChild("Vest")

			if vest then
				vest:Destroy()
			end

			local cap = p.Upgrades["0"]:FindFirstChild("Cap")

			if cap then
				cap:Destroy()
			end
		end
	end
}