local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local ConsumablesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.ConsumablesStore)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local color = Color3.fromRGB(91, 154, 76)

local Assets = ReplicatedStorage.Assets
local CurrentCamera = workspace.CurrentCamera
local festiveTree = Assets.Effects.Client.ChristmasConsumables:WaitForChild("Festive Tree")
local tree = festiveTree.Tree
local particles = festiveTree.Particles

local clone = nil
local steppedConnection = nil

local function startPlacement(p)
	clone = tree:Clone()
	local primaryPart = clone.PrimaryPart
	clone:ScaleTo(0.1)
	spr.target(clone, 0.6, 1.75, { Scale = 1 })

	Create("Highlight", { FillTransparency = 1, Parent = clone })

	local tree2 = primaryPart:WaitForChild("Tree")
	clone.Parent = CurrentCamera

	ConsumablesStore.create({ id = p.Id, target = primaryPart, color = color, range = 16 })

	local v = SpringClass.new(Vector3.new(), 0.8, 10)

	local v2 = PathPlacementCursorController.CurrentPosition
	steppedConnection = RunService.Stepped:Connect(function(_, _: number)
		local currentPosition = PathPlacementCursorController.CurrentPosition
		local v3 = currentPosition - v2
		local magnitude = v3.Magnitude

		v.t = Vector3.new(
			math.clamp(v3.X / 2, -0.7853981633974483, 0.7853981633974483),
			0,
			(math.clamp(-v3.Z / 2, -0.7853981633974483, 0.7853981633974483))
		)

		tree2.Transform = CFrame.new() * CFrame.Angles(v.p.Z, 0, 0) * CFrame.Angles(0, 0, v.p.X)

		if magnitude > 0 then
			clone:PivotTo(CFrame.new(currentPosition))

			v2 = currentPosition
		end
	end)
end

local function stopPlacement(p) -- 2 equivalent calls inferred from this helper
	ConsumablesStore.remove(p.Id)

	if clone then
		clone:Destroy()
		clone = nil
	end

	if steppedConnection then
		steppedConnection:Disconnect()
		steppedConnection = nil
	end
end

local Animator = {}

function Animator.OnEquip(p)
	return TypedPromise.new(function(callback, _, callback2)
		startPlacement(p)
		callback2(function()
			stopPlacement(p) -- inferred equivalent call
		end)

		callback(true)
	end)
end

function Animator.OnUnequip(p)
	return TypedPromise.new(function(callback)
		stopPlacement(p) -- inferred equivalent call
		callback(true)
	end)
end

function Animator.OnUse(data)
	return TypedPromise.new(function(callback, _, _)
		local context = data.Context
		local replicator = data.Replicator
		local folder = replicator.Folder

		local clone2 = tree:Clone()
		local primaryPart = clone2.PrimaryPart
		clone2:PivotTo(CFrame.new(context.position))
		clone2.Parent = workspace

		local clone3 = particles:Clone()
		clone3.Position = context.position + Vector3.new(0, clone3.Size.Y / 2, 0)
		clone3.Parent = CurrentCamera
		TimescaleUtilities.CleanUp(clone3, 5)
		EmitterManager.manualEmit(clone3)

		primaryPart.Place:Play()

		clone2:ScaleTo(0.1)
		spr.target(clone2, 0.6, 1.75, { Scale = 1 })

		task.delay(0.1, function()
			ConsumablesStore.create({
				id = data.Id,
				target = primaryPart,
				color = color,
				range = context.radius,
				owner = data.Executor,
				replicator = replicator,
				infoOffset = Vector3.new(0, 7, 0)
			})
		end)

		local function cleanUp()
			clone2:Destroy()
			ConsumablesStore.remove(data.Id)

			local clone4 = particles:Clone()
			clone4.Position = context.position + Vector3.new(0, clone4.Size.Y / 2, 0)
			clone4.Parent = CurrentCamera
			TimescaleUtilities.CleanUp(clone4, 5)
			EmitterManager.manualEmit(clone4)
		end

		folder.Destroying:Once(function()
			cleanUp()
			callback()
		end)
	end)
end

return Animator