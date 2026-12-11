local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local random = Random.new()
local CurrentCamera = workspace.CurrentCamera

return function(instance, object)
	local environment = instance:WaitForChild("Environment")
	local smallRocks = environment:WaitForChild("SmallRocks")
	local computerParts = instance:WaitForChild("ComputerParts")
	local superComputer = environment:WaitForChild("SuperComputer")

	local children = smallRocks:GetChildren()
	local v = {}
	local positionsByChild = {}

	for _, child in children do
		v[child] = random:NextUnitVector()
		positionsByChild[child] = child.CFrame.Position
	end

	local clone = nil
	local clone2 = nil
	local highlight = nil
	local v2 = nil
	local v3 = nil

	local function getNextComputerPart()
		local children2 = computerParts:GetChildren()
		table.sort(children2, function(a, b): boolean
			return a:GetAttribute("BuyableCost") < b:GetAttribute("BuyableCost")
		end)

		return children2[1]
	end

	local function cleanObjectiveArrow() -- 1 equivalent call inferred from this helper
		if clone then
			clone:Destroy()
			clone = nil
		end

		if clone2 then
			clone2:Destroy()
			clone2 = nil
		end

		if highlight then
			highlight:Destroy()
			highlight = nil
		end

		v2 = nil
		v3 = nil
	end

	local function updateObjectiveArrow()
		if superComputer:GetAttribute("PartsRebuilt") < 8 then
			local children2 = computerParts:GetChildren()
			table.sort(children2, function(a, b): boolean
				return a:GetAttribute("BuyableCost") < b:GetAttribute("BuyableCost")
			end)

			local child = children2[1]

			local position = child:GetPivot().Position

			if not clone then
				clone = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Models"):WaitForChild("PointerArrow"):Clone()
				clone.Parent = CurrentCamera
			end

			if not clone2 then
				clone2 = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Client"):WaitForChild("ObjectiveCircle"):Clone()
			end

			if not highlight then
				highlight = Instance.new("Highlight")
				highlight.OutlineColor = Color3.fromRGB(178, 255, 187)
				highlight.FillTransparency = 1
			end

			v2 = position
			clone2.Position = position - Vector3.new(0, 1, 0) * child:GetBoundingBox().Y
			clone2.Parent = child
			highlight.Parent = child
		else
			cleanObjectiveArrow() -- inferred equivalent call
		end
	end

	object:Mark(computerParts.ChildRemoved:Connect(updateObjectiveArrow))
	object:Mark(GameState.Replicator:GetStateChangedSignal("Wave"):Connect(function(p: number)
		if p == 1 then
			updateObjectiveArrow()
		end
	end))

	object:Mark(RunService.Stepped:Connect(function(time: number, dt: number)
		local timeScale = GameState.TimeScale

		if clone and v2 then
			local v4 = v2 + Vector3.new(0, 1, 0) * (math.sin(time * timeScale * 2) / 2 + 4)
			local v5 = CurrentCamera.CFrame.Position - v4
			local vector3 = Vector3.new(v5.X, 0, v5.Z)
			v4 = v3 and v3:Lerp(v4, dt * timeScale * 4) or v4
			local cframe = CFrame.lookAt(v4, v4 + vector3) * CFrame.Angles(-1.5707963267948966, 0, 0)
			clone.CFrame = cframe
			v3 = v4
		end

		local v4 = tick() * 2
		local v5 = {}
		local children2 = {}

		for _, child in children do
			local v6 = v[child]

			local v7 = positionsByChild[child]
			local rotation = child.CFrame.Rotation

			local v8 = math.max(0.2, 1 - child.Size.Magnitude / 60)

			local v9 = v8 * 0.001
			local v10 = math.clamp(v8 ^ 2, 0.4, 0.8) * 0.1 * 10

			local v11 = v7 + Vector3.new(0, math.sin(v6.Y * 100 + v4) * 0.5 * v10, 0)
			local v12 = rotation * CFrame.Angles(v6.X * v9, v6.Y * v9, v6.Z * v9)

			table.insert(v5, CFrame.new(v11) * v12)
			table.insert(children2, child)
		end

		workspace:BulkMoveTo(children2, v5, Enum.BulkMoveMode.FireCFrameChanged)
	end))
end