local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local DebugController = require(ReplicatedStorage.Client.Controllers.Shared.DebugController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local ToolTipKeybindStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ToolTipKeybindStore)

local channel = NewNetwork.Channel("BumperCart")

local v = {
	BumperCartHorn = {
		Key = Enum.KeyCode.ButtonR2,
		ActionText = "Honk",
		Layout = 1,
		ScaleMultiplier = 0.4
	}
}

local v2 = {
	BumperCartHorn = {
		Key = Enum.UserInputType.MouseButton1,
		ActionText = "Honk",
		Layout = 1,
		ScaleMultiplier = 0.4,
		Icon = "LMB",
		IconSize = 1.35
	}
}

local _ = {
	Intro = "rbxassetid://86864440868562",
	Idle = "rbxassetid://15686958360",
	DriveF = "rbxassetid://113681220936052",
	DriveR = "rbxassetid://131073943836248",
	DriveL = "rbxassetid://122344308383242",
	Reverse = "rbxassetid://124336256419438",
	Bump = "rbxassetid://84454996571964",
	Crash = "rbxassetid://121461784486149"
}

local LocalPlayer = Players.LocalPlayer
local v3 = workspace:WaitForChild("Type").Value == "Lobby"
local function getMap() -- 1 equivalent call inferred from this helper
	if v3 then
		return (workspace:FindFirstChild("NewLobby"))
	end

	return (workspace:FindFirstChild("Map"))
end

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Include
raycastParams.FilterDescendantsInstances = { CollectionService:GetTagged("BumperCarHitbox") }

local Animator = {}
Animator.__index = Animator

local v4 = {}
local Gizmo = DebugController.Gizmo
DebugController.createGizmo("BumperCartRays", function()
	for _, v5 in v4 do
		for _, v6 in v5 do
			Gizmo.PushProperty(Gizmo.Styles.Color, Color3.fromRGB(255, 53, 144))
			Gizmo.PushProperty(Gizmo.Styles.AlwaysOnTop, true)
			Gizmo.Ray:Draw(v6.position, v6.position + v6.direction)
		end
	end
end)

function Animator:Initialize()
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local humanoid = instance:WaitForChild("Humanoid")

	if self.Preview then
		humanoid.HipHeight = 2
		return
	end

	local bumperCart = instance:WaitForChild("BumperCart")

	self._character = instance
	self._root = humanoidRootPart
	self._humanoid = humanoid
	self._running = true
	self._lastBump = nil
	self._hits = {}

	local v5 = self:PlayTrack("rbxassetid://113681220936052")
	local v6 = self:PlayTrack("rbxassetid://131073943836248")
	local v7 = self:PlayTrack("rbxassetid://122344308383242")
	local v8 = self:PlayTrack("rbxassetid://124336256419438")

	local idle = bumperCart.Chassis.Idle
	local volume = idle.Volume
	idle:Play()
	local drive = bumperCart.Chassis.Drive
	local volume2 = drive.Volume
	drive:Play()
	local bump = bumperCart.Chassis.Bump
	local v9 = 1

	local v10 = 0
	local v11 = Vector3.new()
	local function getTotalSpeed() -- 2 equivalent calls inferred from this helper
		local v12 = humanoidRootPart.CFrame.LookVector:Dot(v11) <= 0 and 1 or -1
		return v10 + v12 * v11.Magnitude
	end

	local effects = {}

	for _, effect in pairs(bumperCart.Chassis.DriveParticles1:GetDescendants()) do
		if not (effect:IsA("ParticleEmitter") or effect:IsA("Trail") or effect:IsA("Beam")) then
			continue
		end

		table.insert(effects, effect)
	end

	for _, effect in pairs(bumperCart.Chassis.DriveParticles2:GetDescendants()) do
		if not (effect:IsA("ParticleEmitter") or effect:IsA("Trail") or effect:IsA("Beam")) then
			continue
		end

		table.insert(effects, effect)
	end

	local function toggleParticles(enabled: boolean) -- 1 equivalent call inferred from this helper
		for _, v12 in pairs(effects) do
			v12.Enabled = enabled
		end
	end

	if self.Local then
		channel:onEvent("HitBy", function(vector3: Vector3, p: number)
			if math.abs(p) > 15 then
				self:PlayTrack("rbxassetid://121461784486149")
			else
				self:PlayTrack("rbxassetid://84454996571964")
			end

			v11 = vector3 * p
		end)

		local addBinds = ToolTipKeybindStore.addBinds
		local v12

		if UserInputService.GamepadEnabled and UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1 then
			v12 = v
		else
			v12 = v2
		end

		addBinds(v12)

		ContextActionService:BindActionAtPriority("BumperCartHorn", function(_, p)
			if p ~= Enum.UserInputState.Begin then
				return
			end

			channel:fireServer("Honk")

			return Enum.ContextActionResult.Pass
		end, false, Enum.ContextActionPriority.Low.Value, Enum.KeyCode.ButtonR2, Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch)

		channel:onEvent("Honk", function(instance2)
			local bumperCart2 = instance2:FindFirstChild("BumperCart")

			if bumperCart2 then
				bumperCart2.Chassis.Horn:Play()
			end
		end)
	end

	self:PlayTrack("rbxassetid://86864440868562").Stopped:Wait()

	self.conn = RunService.PostSimulation:Connect(function(dt: number)
		if not self._running then
			return
		end

		local moveDirection = humanoid.MoveDirection
		local vectorToObjectSpace = humanoidRootPart.CFrame:VectorToObjectSpace(moveDirection)

		local v12 = -vectorToObjectSpace.Z * 30
		v10 = math.lerp(v10, v12, dt)
		v11 = v11:Lerp(Vector3.new(0, 0, 0), dt)

		if self.Local then
			local v13 = {}

			local maps = { CollectionService:GetTagged("BumperCartHitbox") }
			local map = getMap() -- inferred equivalent call

			if map then
				table.insert(maps, map)
			end

			raycastParams.FilterDescendantsInstances = maps
			local totalSpeed = getTotalSpeed() -- inferred equivalent call

			if math.abs(totalSpeed) > 2 then
				for i = 0, 7 do
					local v14 = totalSpeed >= 0 and 0 or 1
					local v15 = i * (100 / 7) + -50
					local v16 = (math.cos((math.rad(v15))) * 0.25 + 0.75) * 4
					local unit = ((humanoidRootPart.CFrame * CFrame.Angles(0, math.rad(v14 * 180 + v15), 0) * CFrame.new(0, 0, -v16)).Position - humanoidRootPart.Position).Unit
					local raycastResult = workspace:Raycast(humanoidRootPart.Position, unit * v16, raycastParams)

					v13[i + 1] = {
						position = humanoidRootPart.Position,
						direction = unit * v16
					}

					if raycastResult then
						v13[i + 1].direction = unit * raycastResult.Distance

						if self.Player == LocalPlayer then
							local v17 = 1

							if raycastResult.Instance:HasTag("BumperCartHitbox") then
								local playerFromCharacter = Players:GetPlayerFromCharacter(raycastResult.Instance.Parent)

								if
									playerFromCharacter
									and (not self._hits[playerFromCharacter] or tick() - self._hits[playerFromCharacter] >= 0.1)
								then
									self._hits[playerFromCharacter] = tick()

									local criticalHit = channel:invokeServer(
											"Hit",
											playerFromCharacter,
											(raycastResult.Instance.Position - humanoidRootPart.Position).Unit,
											totalSpeed
										)
										and bumperCart.Chassis.CriticalHit
										or bumperCart.Chassis.Hit
									criticalHit.WorldPosition = raycastResult.Position
									EmitterManager.manualEmit(criticalHit)
									v17 = 2
								end
							end

							local unit2 = (humanoidRootPart.Position - raycastResult.Position).Unit
							local vector3 = Vector3.new(unit2.X, 0, unit2.Z)
							local v18 = humanoidRootPart.Position + vector3 * (v16 - raycastResult.Distance)
							humanoidRootPart.CFrame = CFrame.new(v18, v18 + humanoidRootPart.CFrame.LookVector)
							v10 *= -1 / v17
							v11 *= -1 / v17

							if not self._lastBump or tick() - self._lastBump > 0.5 then
								if math.abs(getTotalSpeed()) > 15 then -- inferred equivalent call
									self:PlayTrack("rbxassetid://121461784486149")
								else
									self:PlayTrack("rbxassetid://84454996571964")
								end

								bump.Pitch = Random.new():NextNumber(0.9, 1.1)
								bump:Play()
								self._lastBump = tick()
							end
						end
					end

					v4[humanoidRootPart] = v13
				end
			end

			humanoidRootPart.CFrame *= CFrame.new(0, 0, -v10 * dt) * CFrame.new(v11 * dt)

			if math.abs(moveDirection.X) > 0 then
				local cframe = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position + moveDirection)
				humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(cframe, dt * 2)
			end

			v6:AdjustWeight((math.pow(math.clamp(vectorToObjectSpace.X, 0.01, 1), 2)))
			v7:AdjustWeight((math.pow(math.clamp(-vectorToObjectSpace.X, 0.01, 1), 2)))
			v5:AdjustWeight((math.clamp(-vectorToObjectSpace.Z, 0.01, 1)))
			v8:AdjustWeight((math.clamp(vectorToObjectSpace.Z, 0.01, 1)))
		end

		local z = math.abs(vectorToObjectSpace.Z)
		v9 = math.lerp(v9, z, dt)

		idle.Volume = volume * (1 - v9)
		drive.Volume = volume2 * v9
		toggleParticles(v10 > 2) -- inferred equivalent call
	end)
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	if self.Preview then
		return
	end

	self._running = false
	v4[self._root] = nil

	if self.conn then
		self.conn:Disconnect()
	end

	if self.Local then
		ToolTipKeybindStore.reset()
		ContextActionService:UnbindAction("BumperCartHorn")
	end
end

return Animator