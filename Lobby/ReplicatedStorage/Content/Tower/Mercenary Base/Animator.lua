local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)

local Animator = {}
Animator.__index = Animator

local Support_Crosshair = ReplicatedStorage.Assets.Effects.Client.Support_Crosshair

local renderSteppedConnection = nil
local clone = nil

local function getPlacement(team: number) -- 1 equivalent call inferred from this helper
	return Promise.new(function(callback, callback2, callback3)
		PathPlacementCursorController.Canceled:Once(function()
			callback2("Canceled")
		end)
		PathPlacementCursorController.OnClicked:Once(function(p, p2)
			local v = GameState.Paths[team][p]

			if not (v and v.PathDistance) then
				callback2(`Invalid Path: GameState.Paths[{team}][{p}]`)
			end

			local v2 = v.PathDistance - p2
			PathPlacementCursorController:Stop()
			callback(p, v2)
		end)
		PathPlacementCursorController:Start({ team = team, uiEnabled = false })

		callback3(function()
			PathPlacementCursorController:Stop()
		end)
	end)
end

local function clean() -- 2 equivalent calls inferred from this helper
	if clone then
		clone:Destroy()
		clone = nil
	end

	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
end

function Animator:Initialize()
	self.AbilityCallbacks = {
		["Air-Drop"] = function()
			clean() -- inferred equivalent call
			clone = Support_Crosshair:Clone()
			clone.Parent = workspace.CurrentCamera

			local cframe = CFrame.new()
			local total = 0

			renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
				local currentPosition = PathPlacementCursorController.CurrentPosition
				local position = workspace.CurrentCamera.CFrame.Position

				cframe = CFrame.lookAt(currentPosition, (Vector3.new(position.X, currentPosition.Y, position.Z)))

				local cframe2 = CFrame.new(currentPosition)

				total += dt
				local v = total * 2
				clone:PivotTo(cframe2)
				clone.OuterRing:PivotTo(cframe2 * CFrame.Angles(0, v, 0))
				clone.Arrow:PivotTo(cframe * CFrame.new(0, math.sin(v) * 0.5, 0))
			end)

			local v, pathName, dist = getPlacement(self.Team):await() -- inferred equivalent call
			clean() -- inferred equivalent call

			if v then
				return { pathName = pathName, dist = dist, directionCFrame = cframe }
			end

			return false
		end
	}

	self.Executables = {
		SpawnPlane = function(p, p2: number, p3: number)
			local v = CatRom.new(p)
			local c130 = ReplicatedStorage.Assets.Effects.Misc.C130
			local clone2 = (c130:FindFirstChild(self.Model.Name) or c130.Default):Clone()
			local root = clone2:WaitForChild("Root")
			local hatch = root:FindFirstChild("hatch")
			local motor6Ds = {}

			for _, motor6D in root:GetChildren() do
				if not (motor6D:IsA("Motor6D") and string.match(motor6D.Name, "^turbine")) then
					continue
				end

				table.insert(motor6Ds, motor6D)
			end

			clone2.Parent = workspace
			local passby = root:FindFirstChild("Passby")

			if passby then
				EasySound.Play({
					id = passby.SoundId,
					parent = root,
					audioGroup = "Towers",
					playbackSpeed = 1,
					destroyOnEnd = true,
					volume = passby.Volume or 1
				})
			end

			local v2 = 0.8726646259971648 / (p3 * 0.3)
			local total = 0
			local heartbeatConnection = nil

			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				local timeScale = GameState.TimeScale
				total += (workspace:GetServerTimeNow() - p2) * timeScale

				local v3 = total / p3
				local solveUniformRotCFrame = v:SolveUniformRotCFrame(v3)

				if hatch then
					local c0 = hatch.C0

					if v3 <= 0.3 then
						hatch.C0 = c0 * CFrame.Angles(0, 0, v2 * dt * timeScale)
					elseif v3 > 0.7 and v3 <= 1 then
						hatch.C0 = c0 * CFrame.Angles(0, 0, -v2 * dt)
					end
				end

				if v3 > 1 then
					v:Destroy()
					heartbeatConnection:Disconnect()
					clone2:Destroy()
				else
					for _, v4 in ipairs(motor6Ds) do
						v4.C0 *= CFrame.Angles(0, 0, 15.707963267948966 * dt * timeScale)
					end

					clone2:PivotTo(solveUniformRotCFrame * CFrame.Angles(0, 3.141592653589793, 0))

					p2 = workspace:GetServerTimeNow()
				end
			end)
		end
	}

	Animation.new({
		Track = self.Model:WaitForChild("Animations").Idle[0],
		Target = self.Model:WaitForChild("AnimationController")
	}):Play()
end

return Animator