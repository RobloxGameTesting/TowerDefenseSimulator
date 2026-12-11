local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)

local random = Random.new()

local renderSteppedConnection = nil
local connection = nil
local clone = nil

local Animator = {}
Animator.__index = Animator

local function getPlacement()
	return Promise.new(function(callback, callback2, callback3)
		local canceledConnection = nil
		local onClickedConnection = nil

		local function fn() -- 2 equivalent calls inferred from this helper
			canceledConnection:Disconnect()
			onClickedConnection:Disconnect()
		end

		PathPlacementCursorController:Start({ uiEnabled = false })

		canceledConnection = PathPlacementCursorController.Canceled:Connect(function()
			fn() -- inferred equivalent call
			callback2("Canceled")
		end)
		onClickedConnection = PathPlacementCursorController.OnClicked:Connect(function(p, p2)
			fn() -- inferred equivalent call
			callback(p, p2)
		end)

		callback3(fn)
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

	if connection then
		connection:Disconnect()
		connection = nil
	end
end

function Animator:DropBomb(data)
	local clone2 = self._extraModels.Bomb:Clone()
	clone2.CFrame = CFrame.new(data.start)
	clone2.Parent = workspace

	local cframe = CFrame.new()
	local cframe2 = CFrame.Angles(random:NextInteger(-1, 1), 0, 0)

	ItemDrop.Drop(data.start, data.goal, clone2, data.dtMultiplier, data.gravity, data.velocity, function(p, p2, p3)
		CFrame.new()
		local v = CFrame.lookAt(p2, (Vector3.new(p3.X, p2.Y, p3.Z))) * cframe:Lerp(cframe2, p / 2)

		return v - v.Position
	end):andThen(function()
		local goal = data.goal

		clone2:Destroy()

		EffectsController.Explosion({
			Position = goal.Position,
			Radius = data.radius / 2
		})
	end)
end

function Animator:Initialize()
	self._extraModels = ReplicatedStorage.Assets.ExtraTowerModels:FindFirstChild(script.Parent.Name):FindFirstChild(self.Model.Name)
		or ReplicatedStorage.Assets.ExtraTowerModels:FindFirstChild(script.Parent.Name):FindFirstChild("Default")

	self.AbilityCallbacks = {
		Airstrike = function()
			clean() -- inferred equivalent call
			clone = ReplicatedStorage.Assets.Effects.Client.Airstrike_Crosshair:Clone()

			clone.Parent = workspace

			local cframe = CFrame.new()

			local originalScale = clone:GetAttribute("OriginalScale")

			clone.OuterRing:ScaleTo(self.Stats.Attributes.AirstrikeRange / originalScale)

			renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
				local currentPosition = PathPlacementCursorController.CurrentPosition
				local position = workspace.CurrentCamera.CFrame.Position

				cframe = CFrame.lookAt(currentPosition, (Vector3.new(position.X, currentPosition.Y, position.Z)))

				clone.OuterRing.Outer.CFrame *= CFrame.Angles(0, math.rad(dt * 90), 0)

				clone.Arrow:PivotTo(cframe * CFrame.new(0, 0, math.sin(1 + tick() * 4) / 4))

				clone:PivotTo(CFrame.new(currentPosition) * CFrame.new(0, 0, 0.025))
			end)
			local v, pathName, pointToEnd = Promise.new(function(callback, callback2, callback3)
				local canceledConnection = nil
				local onClickedConnection = nil

				local function fn() -- 2 equivalent calls inferred from this helper
					canceledConnection:Disconnect()
					onClickedConnection:Disconnect()
				end

				PathPlacementCursorController:Start({ uiEnabled = false })

				canceledConnection = PathPlacementCursorController.Canceled:Connect(function()
					fn() -- inferred equivalent call
					callback2("Canceled")
				end)
				onClickedConnection = PathPlacementCursorController.OnClicked:Connect(function(p, p2)
					fn() -- inferred equivalent call
					callback(p, p2)
				end)

				callback3(fn)
			end):await()
			clean() -- inferred equivalent call

			if v then
				return { pathName = pathName, pointToEnd = pointToEnd, directionCFrame = cframe }
			end

			return false
		end
	}

	self.Executables = {
		StrikePosition = function(p, p2: number, p3: number)
			local v = CatRom.new(p)

			local clone2 = self._extraModels.B2:Clone()
			clone2.Parent = workspace
			local passby = clone2.Root:FindFirstChild("Passby")

			if passby and passby:IsA("Sound") then
				EasySound.Play({
					id = passby.SoundId,
					parent = passby.Parent,
					audioGroup = "Towers",
					playbackSpeed = 1,
					destroyOnEnd = true
				})
			end

			local total = 0
			local heartbeatConnection = nil
			heartbeatConnection = RunService.Heartbeat:Connect(function()
				total += (workspace:GetServerTimeNow() - p2) * GameState.TimeScale

				if total / p3 > 1 then
					v:Destroy()
					heartbeatConnection:Disconnect()
					clone2:Destroy()
				else
					clone2:PivotTo(v:SolveUniformRotCFrame(total / p3) * CFrame.Angles(0, 3.141592653589793, 0))

					p2 = workspace:GetServerTimeNow()
				end
			end)
		end,
		DropBomb = function(p)
			self:DropBomb(p)
		end
	}
end

return Animator