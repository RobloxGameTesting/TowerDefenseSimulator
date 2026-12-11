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
			p2.spinDuration = 1.3

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)

		p.Weapon.Gun1:Destroy()
		folder.Gun1.Parent = p.Weapon

		p2.spinDuration = 1.3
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

		local scarf = folder:FindFirstChild("Scarf")

		if scarf and scarf:FindFirstChild("Torso") then
			p.Upgrades["0"].Shirt:Destroy()
		end

		folder.Gun2.Parent = p.Weapon
	end,
	function(data, folder, p)
		if not RunService:IsClient() then
			p.spinDuration = 1

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)

		local outfit = data.Upgrades["0"]:FindFirstChild("Outfit")

		if outfit then
			outfit:Destroy()
		end

		if data.Name == "Ducky" then
			data.Upgrades["4"].Scarf:Destroy()
		end

		data.Upgrades["0"].Arm:Destroy()
		data.Upgrades["2"].Shades:Destroy()

		data.Weapon.Gun1:Destroy()
		data.Weapon.Gun2:Destroy()

		folder.Gun1.Parent = data.Weapon
		folder.Gun2.Parent = data.Weapon

		p.spinDuration = 1
	end
}