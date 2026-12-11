local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local particles = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Particles")
local ConfuseVisuals = {}

function ConfuseVisuals.onAdded(p, _)
	local model = p.Model

	if not model then
		return nil
	end

	local head = model:FindFirstChild("Head")

	if not head then
		return nil
	end

	local confused = particles:FindFirstChild("Confused")

	if not confused then
		return nil
	end

	local clone = confused:Clone()
	clone.Parent = head

	local root = clone:FindFirstChild("Root")

	if root then
		local trail1 = root:FindFirstChild("Trail1")
		local trail2 = root:FindFirstChild("Trail2")

		if trail1 then
			trail1.Enabled = true
		end

		if trail2 then
			trail2.Enabled = true
		end
	end

	local total = 0
	return {
		effect = clone,
		connection = RunService.Heartbeat:Connect(function(dt)
			if not (head and head.Parent) then
				return
			end

			total += 4.71238898038469 * dt
			local v = head.Size.Y * 0.5
			local v2 = head.Position + Vector3.new(0, v, 0)
			clone:PivotTo(CFrame.new(v2) * CFrame.Angles(0, total, 0))
		end)
	}
end

function ConfuseVisuals.onRemoved(_, _, p)
	if not p then
		return
	end

	if p.connection then
		p.connection:Disconnect()
	end

	if p.effect then
		p.effect:Destroy()
	end
end

return ConfuseVisuals