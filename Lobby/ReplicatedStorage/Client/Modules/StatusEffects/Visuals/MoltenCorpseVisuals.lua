local MoltenCorpseVisuals = {}

function MoltenCorpseVisuals.onAdded(state, _)
	if not state.Replicator then
		return nil
	end

	local v = {}
	local connection = nil
	connection = state.Replicator:GetStateChangedSignal("Revived"):Connect(function(flag: boolean)
		if not flag then
			return
		end

		connection:Disconnect()

		local model = state.Model

		if not model then
			return
		end

		state.AnimationsFrozen = true
		local animator = model:FindFirstChildWhichIsA("Animator", true)

		if animator then
			local function freezeTrack(instance) -- 2 equivalent calls inferred from this helper
				instance:AdjustSpeed(0)
				instance:SetAttribute("Speed", 0)
			end

			for _, v2 in animator:GetPlayingAnimationTracks() do
				freezeTrack(v2) -- inferred equivalent call
			end

			v.animationPlayedConn = animator.AnimationPlayed:Connect(function(instance)
				task.defer(function()
					if state.AnimationsFrozen then
						freezeTrack(instance) -- inferred equivalent call
					end
				end)
			end)
		end

		for _, descendant in model:GetDescendants() do
			if descendant:IsA("BasePart") then
				descendant.Color = descendant.Color:Lerp(Color3.fromRGB(27, 42, 53), 0.9)
				descendant.Material = Enum.Material.Basalt

				if descendant.Transparency < 1 then
					descendant.Transparency = 0
				end

				if descendant:IsA("MeshPart") then
					descendant.TextureID = ""
				end
			elseif descendant:IsA("SurfaceAppearance") then
				descendant:Destroy()
			elseif descendant:IsA("Motor6D") then
				local weldConstraint = Instance.new("WeldConstraint")
				weldConstraint.Part0 = descendant.Part0
				weldConstraint.Part1 = descendant.Part1
				weldConstraint.Name = descendant.Name
				weldConstraint.Parent = descendant.Parent
				descendant:Destroy()
			elseif descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
				descendant.Enabled = false
			end
		end
	end)

	v.reviveConn = connection
	return v
end

function MoltenCorpseVisuals.onRemoved(p, _, p2)
	p.AnimationsFrozen = false

	if not p2 then
		return
	end

	if p2.reviveConn then
		p2.reviveConn:Disconnect()
	end

	if p2.animationPlayedConn then
		p2.animationPlayedConn:Disconnect()
	end
end

return MoltenCorpseVisuals