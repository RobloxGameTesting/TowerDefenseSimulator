game:GetService("TweenService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService2 = require(ReplicatedStorage.Client.Modules.TweenService)

local channel = Network.Channel("Map")
local heartbeatConnection = nil

local function loadAnimations(kronusModel)
	local animator = kronusModel:WaitForChild("AnimationController"):WaitForChild("Animator")
	local animations = kronusModel:WaitForChild("Animations")
	local tracksByName = {}

	for _, child in pairs(animations:GetChildren()) do
		local animation = Instance.new("Animation")
		animation.AnimationId = child.AnimationId
		tracksByName[child.Name] = animator:LoadAnimation(animation)
		animation:Destroy()
	end

	return tracksByName
end

local function findClosestNode(position: Vector3, children)
	local v = 1e999
	local position2 = nil

	for _, item in pairs(children) do
		local magnitude = (position - item.Position).Magnitude

		if not (magnitude < v) then
			continue
		end

		position2 = item.Position
		v = magnitude
	end

	return position2
end

local KronusExitSequence = {}

function KronusExitSequence.init(instance, object)
	local environment = instance:WaitForChild("Environment")
	local escapeNodes = environment:WaitForChild("EscapeNodes")
	local kronusModel = environment:WaitForChild("KronusModel")
	local v = loadAnimations(kronusModel)

	object:Mark(channel:On("KronusExitSequence", function(cframe: CFrame)
		kronusModel:PivotTo(cframe)

		if v.Death then
			v.Death:Play()

			EasySound.Play({
				id = 140041347544734,
				parent = kronusModel.PrimaryPart,
				destroyOnEnd = true,
				soundGroupName = "Enemies",
				volume = 1,
				emitter = { RollOffMaxDistance = 100 }
			})
		end

		TimescaleUtilities.Wait(2)
		v.Death:AdjustSpeed(0.9)
		TimescaleUtilities.Wait(0.1)

		local function flyToNode(closestNode: Vector3, p: number, value: number?)
			local position = kronusModel.PrimaryPart.Position
			local v2 = closestNode + Vector3.new(0, kronusModel.PrimaryPart.Size.Y / 1.5, 0)
			local v3 = (position + v2) / 2 + Vector3.new(0, v2.Y - position.Y + 4 / (value or 1), 0)

			local v4 = CatRom.new(
				{ Vector3.new(position.X, position.Y, position.Z), v3, (Vector3.new(v2.X, v2.Y, v2.Z)) },
				0.25
			)

			v4:PrecomputeArcLengthParams(15)
			local solveUniformLength = v4:SolveUniformLength(0, 1)

			local v5 = 0
			local total = 0
			local flag = false
			local v6 = false

			if heartbeatConnection then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end

			local v7 = solveUniformLength / p

			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				if not (kronusModel and kronusModel.Parent) then
					heartbeatConnection:Disconnect()
					return
				end

				total += dt * GameState.TimeScale
				local v8 = math.clamp(total / v7, 0, 1)

				local value2 = TweenService:GetValue(v8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

				v5 = value2 * solveUniformLength
				local v9 = math.clamp(v5 / solveUniformLength, 0, 1)

				local solveUniformPosition = v4:SolveUniformPosition(v9)
				local solveUniformTangent = v4:SolveUniformTangent(v9)
				local vector3 = Vector3.new(solveUniformTangent.X, 0, solveUniformTangent.Z)

				kronusModel:PivotTo(CFrame.lookAt(solveUniformPosition, solveUniformPosition + vector3))

				if value2 > 0.9 and not v6 then
					v6 = true
					Shaker:Shake({ 5, 7 }, 0, 0.6)
					EasySound.Play({
						id = 130755397358635,
						parent = kronusModel.PrimaryPart,
						destroyOnEnd = true,
						soundGroupName = "Enemies",
						volume = 1,
						emitter = { RollOffMaxDistance = 100 }
					})
				end

				if v8 >= 1 then
					heartbeatConnection:Disconnect()
					heartbeatConnection = nil
					flag = true
				end
			end)

			repeat
				RunService.Heartbeat:Wait()
			until flag
		end

		for i = 1, 4 do
			local closestNode = findClosestNode(kronusModel.PrimaryPart.Position, escapeNodes[i]:GetChildren())

			TweenService2:Create(kronusModel.PrimaryPart, TweenInfo.new(0.45), {
				CFrame = CFrame.lookAt(
					kronusModel.PrimaryPart.Position,
					(Vector3.new(closestNode.X, kronusModel.PrimaryPart.Position.Y, closestNode.Z))
				)
			}):Play()

			TimescaleUtilities.Wait(0.45)

			if i > 1 then
				EasySound.Play({
					id = 81878792621148,
					parent = kronusModel.PrimaryPart,
					destroyOnEnd = true,
					soundGroupName = "Enemies",
					volume = 1,
					emitter = { RollOffMaxDistance = 100 }
				})

				if v.Leap then
					v.Leap:Play()
					v.Leap:AdjustSpeed(0.9)
				end
			end

			TimescaleUtilities.Wait(0.2)
			Shaker:Shake({ 4.2, 4.2 }, 0, 0.25)

			flyToNode(closestNode, 50, i == 4 and 0.2 or nil)
		end

		kronusModel:PivotTo(environment.SpawnLocation.CFrame * CFrame.new(0, -100, 0))
	end))
end

function KronusExitSequence.cleanup(_, object)
	object:Sweep()
end

return KronusExitSequence