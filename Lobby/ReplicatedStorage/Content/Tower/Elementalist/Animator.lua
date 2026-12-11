local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local children = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Client"):WaitForChild("ScrapMetal"):GetChildren()

local Animator = {}
Animator.__index = Animator

local v = { [true] = Color3.fromRGB(12, 239, 255), [false] = Color3.fromRGB(255, 22, 138) }

local v2 = { ["Frost"] = Color3.fromRGB(0, 255, 255), Fire = Color3.fromRGB(255, 166, 0) }

local v3 = { ["Frost"] = Color3.fromRGB(93, 171, 159), Fire = Color3.fromRGB(146, 165, 82) }

local v4 = { Frost = "Fire", Fire = "Frost" }

local raycastParams = RaycastParams.new()

function Animator:_pathPlacement()
	if self._currentPromise then
		self._currentPromise:cancel()
		self._currentPromise = nil
	end

	if self._placement then
		self._placement:cancel()
		self._placement = nil
	end

	self.Maid:Mark(function()
		if self._currentPromise then
			self._currentPromise:cancel()
			self._currentPromise = nil
		end
	end)

	self._currentPromise = TypedPromise.new(function(callback, _, callback2)
		if self._maid then
			self._maid:Sweep()
		end

		local maid = Maid.new()

		self._maid = maid

		local function finish(...)
			maid:Sweep()
			self._currentPromise = nil

			callback(...)
		end

		callback2(function()
			self._currentPromise = nil
			maid:Sweep()
		end)

		local range = self:GetRange()

		local clone = ReplicatedStorage.Assets.Effects.Client.Circle:Clone()
		clone.Size = Vector3.new(0, 0, 0)
		spr.target(clone, 0.6, 4, {
			Size = Vector3.new(range * 2, 0, range * 2)
		})

		clone.Position = self.BottomPosition
		clone.Parent = workspace.Trash

		maid:Mark(clone)

		self.crossHair = ReplicatedStorage.Assets.Effects.Client.Reposition_Crosshair:Clone()
		self.crossHair.Parent = workspace.Terrain
		self.crossHair:ScaleTo(0.5)
		local outerTarget = self.crossHair.OuterRing.OuterTarget

		self:ToggleReposition({ enabled = true, range = range })

		maid:Mark(function()
			self:ToggleReposition({ enabled = false })

			self.crossHair:Destroy()
		end)

		local currentPosition = nil
		local position = nil
		maid:Mark(RunService.RenderStepped:Connect(function(dt)
			currentPosition = PathPlacementCursorController.CurrentPosition
			self.crossHair.OuterRing.Cross.CFrame *= CFrame.Angles(0, math.rad(90 * dt), 0)

			local raycastResult = workspace:Raycast(
				currentPosition + Vector3.new(0, 100, 0),
				Vector3.new(0, -1000, 0),
				raycastParams
			)

			local outerTarget2 = outerTarget
			local cframe

			if raycastResult then
				cframe = CFrame.new(raycastResult.Position)
			else
				cframe = CFrame.new(currentPosition)
			end

			outerTarget2.CFrame = cframe
			self.crossHair:PivotTo(CFrame.new(currentPosition) * CFrame.new(0, 0.025, 0))

			if range < (currentPosition - self.Model.HumanoidRootPart.Position).Magnitude then
				self.crossHair.Highlight.FillColor = v[false]
			else
				self.crossHair.Highlight.FillColor = v[not PathPlacementCursorController.CantPlace]
			end

			position = raycastResult and raycastResult.Position or currentPosition
		end))

		local placement = SharedControllerFunctions.getPlacement()
		self._placement = placement
		maid:Mark(function()
			placement:cancel()

			if self._placement == placement then
				self._placement = nil
			end
		end)

		local v5 = placement:awaitStatus()

		if range < (currentPosition - self.Model.HumanoidRootPart.Position).Magnitude then
			finish(false)
		elseif v5 == "Rejected" then
			finish(false)
		else
			finish(position)
		end
	end)

	return self._currentPromise
end

function Animator:_playAnimation(p: string, value)
	return self:Animate(p, nil, { value or 0.1 })
end

function Animator:_playSound(childName: string)
	local sound = self.Model.HumanoidRootPart:FindFirstChild(childName)

	if sound and sound:IsA("Sound") then
		EasySound.Play({
			id = sound.SoundId,
			parent = self.Model.HumanoidRootPart,
			audioGroup = "Towers",
			playbackSpeed = sound.PlaybackSpeed,
			destroyOnEnd = true,
			timeScaled = true
		})
	end
end

function Animator:_fireTarget(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local torso = instance:FindFirstChild("Torso")
	local head = instance:FindFirstChild("Head")
	local position = torso and torso.Position or primaryPart.Position
	local v5

	if head then
		v5 = head.Position or position
	else
		v5 = position
	end

	self:Face(position)
	SharedControllerFunctions.AimArmsAt(self, position)
	SharedControllerFunctions.AimHeadAt(self, v5)

	local str = Enum2.Element.ToString(self.Options.Element)

	EmitterManager.manualEmit(self.Model.Weapon.Gun.Handle[str])

	self:_playSound(str)

	local color = v2[Enum2.Element.ToString(self.Options.Element)] or nil

	self:Bullet({
		Start = self.Model.Weapon.Gun.Handle.Fire.WorldPosition,
		End = position,
		Size = 0.05,
		Spread = 20,
		Color = color
	})
end

function Animator:Initialize()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { workspace:WaitForChild("Ground") }

	local v5 = { "FrostFire_FrostCanisterNeon", "FrostFire_FireCanisterNeon" }
	local parts = {}

	for _, part in self.Model:GetDescendants() do
		if not part:IsA("BasePart") or not string.find(part.Name, "Neon") or table.find(v5, part.Name) then
			continue
		end

		table.insert(parts, part)
	end

	self:Thread(function()
		local target = self:FindTarget()

		if target then
			self:_fireTarget(target)

			self._currentFire = self:_playAnimation("Fire", 0)
			self:Delay(self:GetCooldown())
			self._currentFire:Stop(1)
		end
	end)

	self.Executables = {
		Build = function(p)
			self:_playSound("Build")

			self.Maid:Mark(task.spawn(function()
				for i = 1, 4 do
					if not self:IsAlive() then
						break
					end

					EffectsController.Cash(
						self.Model.HumanoidRootPart.Position,
						p,
						children[Random.new():NextInteger(1, #children)]
					)

					task.wait(i / 10)
				end
			end))

			local position = self.Model.HumanoidRootPart.Position

			self.Model.HumanoidRootPart.CFrame = CFrame.new(position, (Vector3.new(p.X, position.Y, p.Z)))

			self.Model.Weapon.Hammer.Hammer.Transparency = 0
			self:_playAnimation("Build", 0)

			self:Delay(2, function()
				local weapon = self.Model:FindFirstChild("Weapon")
				local hammer = weapon and weapon:FindFirstChild("Hammer")
				local hammer2 = hammer and hammer:FindFirstChild("Hammer")

				if hammer2 then
					hammer2.Transparency = 1
				end
			end)
		end,
		Stomp = function()
			self:_playSound("HeatBlast")

			if self._currentFire then
				self._currentFire:Stop(0)
			end

			if self._currentReload then
				self._currentReload:Stop(0)
			end

			self:_playAnimation("Stomp", 0)
		end,
		ChangeOption = function()
			self.Maid:Mark(TimescaleUtilities.Delay(0.8, function()
				if not self:IsAlive() then
					return
				end

				local str = Enum2.Element.ToString(self.Options.Element)

				for _, instance in parts do
					TweenService:Create(instance, TweenInfo.new(0.5), { Color = v3[str] }):Play()
				end

				for _, child in self.Model.Weapon.Gun[str]:GetChildren() do
					child.Transparency = 0
				end

				for _, child in self.Model.Weapon.Gun[v4[str]]:GetChildren() do
					child.Transparency = 1
				end
			end))

			if self._currentFire then
				self._currentFire:Stop()
			end

			self:_playSound("Reload")

			self._currentReload = self:_playAnimation("Reload")
		end,
		Heatwave = function(p, p2)
			Shaker:Shake({ 1, 40, 0, 1.5 }, 0.1, 1.1)

			local clone = ReplicatedStorage.Assets.Effects.Client.HeatWave:Clone()
			clone.CFrame = self.Model.HumanoidRootPart.CFrame
			clone.Parent = workspace
			clone.Size = Vector3.new(0, 1.5, 0)

			local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			local total = 0

			for _, image in clone:GetDescendants() do
				if image:IsA("ImageLabel") then
					TweenService:Create(image, tweenInfo, { ImageTransparency = 1 }):Play()
				end
			end

			TweenService:Create(clone, tweenInfo, { Transparency = 1 }):Play()

			local heartbeatConnection = nil
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				if self:IsAlive() then
					total += dt * GameState.TimeScale * p2

					if total >= 1 then
						heartbeatConnection:Disconnect()
						heartbeatConnection = nil
					end

					local v6 = p * total

					clone.Size = Vector3.new(v6 * 2, 1.5, v6 * 2)
				else
					heartbeatConnection:Disconnect()
					heartbeatConnection = nil
					clone:Destroy()
				end
			end)
			self.Maid:Mark(heartbeatConnection)
		end
	}

	self.AbilityCallbacks = {
		["Ice Turret"] = function()
			local v6, position = self:_pathPlacement():await()

			return not not v6 and position ~= false and { position = position }
		end
	}

	SharedControllerFunctions.RegisterJoints(self, {
		self.Model.Torso["Right Shoulder"],
		self.Model.Torso["Left Shoulder"]
	})
end

return Animator