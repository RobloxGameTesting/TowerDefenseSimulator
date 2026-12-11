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
			p.MaxTime = 1.35
		end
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
			p2.DefenseMelt = 5

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
		p.Weapon.Handle.Start.FrostBurn.Enabled = true
	end,
	function(data, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)

		if data.Name == "IcyTea" then
			data.Upgrades["0"].Outfit:Destroy()
		end

		if data.Name == "Foam" then
			local handle = folder.Handle
			handle.Start.FrostBurn.Enabled = true

			data.Weapon.Handle:Destroy()
			handle.Parent = data.Weapon
		else
			data.Weapon.Handle.Transparency = 1
			data.Weapon.Handle.Start.FrostBurn.Enabled = false
			data.Weapon.Handle.Parent = data.Upgrades["0"]

			folder.Handle2.Parent = data.Weapon
			data.Weapon.Handle2.Start.FrostBurn.Enabled = true
		end
	end,
	function(p, folder, p2)
		if RunService:IsClient() then
			if p.Name ~= "Deep Freeze" and p.Name ~= "Foam" then
				for _, part in pairs(p.Upgrades["4"]:GetChildren()) do
					if not (part:IsA("BasePart") or part:IsA("MeshPart") or part:IsA("UnionOperation")) then
						continue
					end

					part.Transparency = 1
				end

				if p.Name ~= "Mint Choco" then
					p.Upgrades["3"].Hat:Destroy()
				end
			end

			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)
		else
			p2.DefenseMelt = 10
			p2.MaxTime = 1.5
		end
	end
}