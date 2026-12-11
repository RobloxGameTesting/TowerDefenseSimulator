local RunService = game:GetService("RunService")

return {
	function(p, folder, _)
		if RunService:IsClient() then
			return table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					if p.Name == "Ghost" then
						part.Transparency = 0.6
					else
						part.Transparency = 0
					end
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
				if p.Name == "Ghost" then
					part.Transparency = 0.6
				else
					part.Transparency = 0
				end
			end
		end)
	end,
	function(data, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				if data.Name == "Ghost" then
					part.Transparency = 0.6
				else
					part.Transparency = 0
				end
			end
		end)

		local minigun = folder.Minigun

		if data.Weapon.Minigun.Handle.Barrel.MaxVelocity > 0 then
			for _, motor6D in pairs(minigun:GetDescendants()) do
				if motor6D:IsA("Motor6D") and motor6D.Name == "Barrel" then
					motor6D.MaxVelocity = 0.4
				end
			end
		end

		data.Upgrades["0"].Sleeves:Destroy()

		data.Weapon:ClearAllChildren()
		minigun.Parent = data.Weapon
	end,
	function(data, folder, data2)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				if data.Name == "Ghost" then
					part.Transparency = 0.6
				else
					part.Transparency = 0
				end
			end
		end)

		if folder:FindFirstChild("Turret") then
			if data.Weapon.Minigun.Handle.Barrel.MaxVelocity > 0 then
				folder.Turret.Handle.Barrel.MaxVelocity = 0.4
			end

			data.Weapon:ClearAllChildren()
			folder.Turret.Parent = data.Weapon
		else
			local minigun = folder.Minigun

			if data.Weapon.Minigun.Handle.Barrel.MaxVelocity > 0 then
				for _, motor6D in pairs(minigun:GetDescendants()) do
					if motor6D:IsA("Motor6D") and motor6D.Name == "Barrel" then
						motor6D.MaxVelocity = 0.4
					end
				end
			end

			data.Weapon:ClearAllChildren()
			minigun.Parent = data.Weapon
		end

		if folder:FindFirstChild("Outfit") then
			data.Upgrades["0"].Armor:Destroy()
			data.Upgrades["3"].Armor:Destroy()
			data.Upgrades["0"].Outfit:Destroy()
		end

		if data.Name == "Golden" then
			if data2.fireAnim.IsPlaying then
				data2.fireAnimMax:Play()
			end

			data2.fireAnim:Stop()
			data2.holster:Stop()
		end

		data.Upgrades["1"].Mask:Destroy()
		data.Upgrades["2"].Goggles:Destroy()
	end
}