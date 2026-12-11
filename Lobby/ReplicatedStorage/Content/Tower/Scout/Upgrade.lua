local RunService = game:GetService("RunService")

return {
	function(_, folder, _)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)
		end
	end,
	function(_, folder, _)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)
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

		local shirt = folder:FindFirstChild("Shirt")
		local shirt2 = p.Upgrades["0"]:FindFirstChild("Shirt")

		if shirt and shirt2 then
			shirt2:Destroy()
		end

		p.Weapon.Gun1:Destroy()
		folder.Gun1.Parent = p.Weapon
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

		if data.Name == "Cookie" then
			data.Upgrades["3"].Armor:Destroy()
			data.Upgrades["1"].Gloves:Destroy()
			folder.Outfit.Torso.Embers.Enabled = true
			folder.Outfit.Torso.PointLight.Enabled = true
		end

		local outfit = folder:FindFirstChild("Outfit")
		local outfit2 = data.Upgrades["0"]:FindFirstChild("Outfit")

		if outfit and outfit2 then
			outfit2:Destroy()
		end

		local shirt = folder:FindFirstChild("Shirt")
		local shirt2 = data.Upgrades["0"]:FindFirstChild("Shirt")

		if shirt and shirt2 then
			shirt2:Destroy()
		end

		folder.Gun2.Parent = data.Weapon
	end
}