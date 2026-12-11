local RunService = game:GetService("RunService")

return {
	function(_, folder, _)
		if RunService:IsClient() then
			for _, part in folder:GetDescendants() do
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end
		end
	end,
	function(p, folder, _)
		if RunService:IsClient() then
			for _, part in folder:GetDescendants() do
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end

			p.Upgrades["0"].Pack:Destroy()

			local outfit = folder:FindFirstChild("Outfit")

			if outfit then
				outfit:Destroy()
			end
		end
	end,
	function(p, folder, _)
		if RunService:IsClient() then
			for _, part in folder:GetDescendants() do
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end

			local sleeves = p.Upgrades["0"]:FindFirstChild("Sleeves")

			if sleeves then
				sleeves:Destroy()
				local gloves = p.Upgrades["1"]:FindFirstChild("Gloves")

				if gloves then
					gloves:Destroy()
				end
			end
		end
	end,
	function(_, folder, _)
		if RunService:IsClient() then
			for _, part in folder:GetDescendants() do
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end
		end
	end,
	function(folder, folder2, p)
		if RunService:IsClient() then
			for _, part in folder2:GetDescendants() do
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end

			folder.Upgrades["1"].Goggles:Destroy()
			folder.Upgrades["2"].Pack:Destroy()

			local helmet = folder.Upgrades["3"]:FindFirstChild("Helmet")

			if helmet then
				helmet:Destroy()
			end

			local beamColor = folder2:GetAttribute("BeamColor") or Color3.fromRGB(180, 119, 255)
			p.beamColor = beamColor

			if p._beams then
				for _, beam in p._beams do
					if typeof(beam) ~= "function" then
						beam.Color = beamColor
					end
				end
			end

			local armor = folder2:FindFirstChild("Armor") and folder.Upgrades["3"]:FindFirstChild("Armor")

			if armor then
				armor:Destroy()
			end

			local hood = folder2:FindFirstChild("Hood") and folder.Upgrades["4"]:FindFirstChild("Hood")

			if hood then
				hood:Destroy()
			end

			local outfit = folder2:FindFirstChild("Outfit") and folder.Upgrades["0"]:FindFirstChild("Outfit")

			if outfit then
				outfit:Destroy()
			end

			if folder.Name ~= "Hazmat" then
				for _, descendant in pairs(folder:GetDescendants()) do
					if
						descendant:IsA("BasePart")
						and descendant.Material == Enum.Material.Neon
						and descendant.Name ~= "GridPart"
					then
						descendant.Color = beamColor
					elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") then
						descendant.Color = ColorSequence.new(beamColor, beamColor)
					end
				end
			end
		end
	end
}