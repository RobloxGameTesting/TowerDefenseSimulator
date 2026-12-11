local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local buffs = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Buffs")
local SlimedVisuals = {}

function SlimedVisuals.onAdded(data, _)
	local model = data.Model

	if not model then
		return nil
	end

	local primaryPart = model.PrimaryPart

	if not primaryPart then
		return nil
	end

	local slime = buffs:FindFirstChild("Slime") or buffs:FindFirstChild("Slowed")

	if not slime then
		return nil
	end

	local node = primaryPart:FindFirstChild("Node")
	local v = not (node and node:IsA("Attachment")) and 2 or math.abs(node.Position.Y)

	local clone = slime:Clone()
	clone:ScaleTo(v * 1)
	clone:PivotTo(model:GetPivot())

	local part = clone:FindFirstChild("Part")

	if part and part:IsA("BasePart") then
		local floorAttachment = part:FindFirstChild("FloorAttachment")

		if floorAttachment then
			floorAttachment.Position = Vector3.new(0, -v, 0)
		end

		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = part
		weldConstraint.Part1 = primaryPart
		weldConstraint.Parent = part
	end

	clone.Parent = data.Hitbox or model

	local emitters = {}

	for _, emitter in clone:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			table.insert(emitters, emitter)
		end
	end

	local connection = nil

	if data.Replicator then
		connection = data.Replicator:GetStateChangedSignal("Health"):Connect(function(p)
			if p <= 0 then
				clone:Destroy()

				if connection then
					connection:Disconnect()
					connection = nil
				end
			end
		end)
	end

	return { model = clone, emitters = emitters, healthConn = connection }
end

function SlimedVisuals.onUpdated(_, _, p)
	if not (p and p.emitters) then
		return
	end

	local timeScale = math.max(GameState.TimeScale or 1, 0)

	for _, emitter in p.emitters do
		if emitter.Parent then
			emitter.TimeScale = timeScale
		end
	end
end

function SlimedVisuals.onRemoved(_, _, p)
	if not p then
		return
	end

	if p.model then
		p.model:Destroy()
	end

	if p.healthConn then
		p.healthConn:Disconnect()
	end
end

return SlimedVisuals