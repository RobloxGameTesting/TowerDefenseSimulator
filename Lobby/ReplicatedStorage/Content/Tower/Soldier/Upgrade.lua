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
	function(p, folder, _)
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

		p.Upgrades["0"].Vest:Destroy()

		local gun = p.Weapon.Gun
		gun.Drum.Transparency = 0
		gun.Mag.Transparency = 1
	end,
	function(p, folder, _)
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

		p.Upgrades["0"].Outfit:Destroy()
		p.Upgrades["0"].Cap:Destroy()
		p.Upgrades["3"].Vest:Destroy()

		p.Weapon.Gun:Destroy()
		folder.Gun.Parent = p.Weapon
	end
}