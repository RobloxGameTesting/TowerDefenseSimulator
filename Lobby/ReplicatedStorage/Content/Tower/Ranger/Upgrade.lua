local RunService = game:GetService("RunService")

return {
	function(_, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, instance)
			if instance:IsA("BasePart") then
				instance.Transparency = 0
			elseif instance:IsA("Beam") or instance.Name == "Laser" and instance:IsA("ParticleEmitter") then
				instance.Enabled = true
			end
		end)
	end,
	function(_, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, instance)
			if instance:IsA("BasePart") then
				instance.Transparency = 0
			elseif instance:IsA("Beam") or instance.Name == "Laser" and instance:IsA("ParticleEmitter") then
				instance.Enabled = true
			end
		end)
	end,
	function(data, folder, p)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, instance)
				if instance:IsA("BasePart") then
					instance.Transparency = 0
				elseif instance:IsA("Beam") or instance.Name == "Laser" and instance:IsA("ParticleEmitter") then
					instance.Enabled = true
				end
			end)

			data.Weapon.Sniper:Destroy()
			folder.Sniper.Parent = data.Weapon
			data.Upgrades["2"].Laser:Destroy()

			if data.Name == "Wraith" then
				data.Upgrades["0"].Chestplate1.Transparency = 1
			end
		else
			p.Lead = true
		end
	end,
	function(_, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, instance)
			if instance:IsA("BasePart") then
				instance.Transparency = 0
			elseif instance:IsA("Beam") or instance.Name == "Laser" and instance:IsA("ParticleEmitter") then
				instance.Enabled = true
			end
		end)
	end,
	function(data, folder, _)
		if RunService:IsClient() then
			data.Upgrades["2"].Shades:Destroy()

			table.foreach(folder:GetDescendants(), function(_, instance)
				if instance:IsA("BasePart") then
					instance.Transparency = 0
				elseif instance:IsA("Beam") or instance.Name == "Laser" and instance:IsA("ParticleEmitter") then
					instance.Enabled = true
				end
			end)

			data.Weapon.Sniper:Destroy()
			folder.Sniper.Parent = data.Weapon

			if folder:FindFirstChild("Colors") then
				data.Upgrades["0"].Colors:Destroy()

				local armor = data.Upgrades["4"]:FindFirstChild("Armor")

				if armor then
					armor:Destroy()
				end

				local bag = data.Upgrades["3"]:FindFirstChild("Bag")

				if bag then
					bag:Destroy()
				end
			end

			if data.Name == "Wraith" then
				data.Upgrades["3"].Chestplate2.Transparency = 1
				data.Upgrades["1"].BraceR.Transparency = 1
				data.Upgrades["1"].BraceL.Transparency = 1
			end
		end
	end
}