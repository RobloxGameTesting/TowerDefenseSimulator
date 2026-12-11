local ReplicatedStorage = game:GetService("ReplicatedStorage")

local particles = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Particles")
local BurnVisuals = {}

function BurnVisuals.onAdded(p, _)
	local hitbox = p.Hitbox or p.Part

	if not hitbox then
		return nil
	end

	local flames = particles:FindFirstChild("Flames")

	if not flames then
		return nil
	end

	local clones = {}

	for _, child in flames:GetChildren() do
		local clone = child:Clone()
		clone.Parent = hitbox
		clone.Enabled = true
		table.insert(clones, clone)
	end

	return { particles = clones }
end

function BurnVisuals.onRemoved(_, _, p)
	if not (p and p.particles) then
		return
	end

	for _, emitter in p.particles do
		if emitter:IsA("ParticleEmitter") then
			emitter.Enabled = false
			task.delay(emitter.Lifetime.Max, function()
				emitter:Destroy()
			end)
		else
			emitter:Destroy()
		end
	end
end

return BurnVisuals