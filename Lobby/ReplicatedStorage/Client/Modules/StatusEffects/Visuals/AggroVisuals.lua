local ReplicatedStorage = game:GetService("ReplicatedStorage")

local buffs = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Buffs")
local AggroVisuals = {}

function AggroVisuals.onAdded(p, _)
	local model = p.Model

	if not model then
		return nil
	end

	local primaryPart = model.PrimaryPart

	if not primaryPart then
		return nil
	end

	local aggro = buffs:FindFirstChild("Aggro")

	if not aggro then
		return nil
	end

	local y = math.abs(primaryPart.Node.Position.Y)

	local clone = aggro:Clone()
	clone:ScaleTo(y * 2)
	clone:PivotTo(model:GetPivot())
	clone.Part.FloorAttachment.Position = Vector3.new(0, -y, 0)
	clone.Part.WeldConstraint.Part1 = primaryPart
	clone.Parent = workspace.CurrentCamera

	local connection = nil

	if p.Replicator then
		connection = p.Replicator:GetStateChangedSignal("Health"):Connect(function(p2)
			if p2 <= 0 then
				clone:Destroy()

				if connection then
					connection:Disconnect()
				end
			end
		end)
	end

	return { model = clone, healthConn = connection }
end

function AggroVisuals.onRemoved(_, _, p)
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

return AggroVisuals