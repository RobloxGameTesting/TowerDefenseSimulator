local Animator = {}
Animator.__index = Animator

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Krampus = ReplicatedStorage.Assets.Effects.Mob:WaitForChild("Krampus")

local children = Krampus.Shards:GetChildren()

function Animator:Initialize()
	local model = self.Model

	self.PositionOffset = -self.PrimaryPart.Node.Position

	local random = Random.new()

	local humanoidRootPart = model.HumanoidRootPart
	local cframe = humanoidRootPart.CFrame

	local emitters = {}
	local clone = nil
	local v = false

	for _, emitter in model.Weapon.Staff_Rock_FX:GetChildren() do
		if emitter:IsA("ParticleEmitter") then
			table.insert(emitters, emitter)
		end
	end

	for _, v2 in emitters do
		local numberSequenceKeypoints = {}

		for _, keypoint in v2.Size.Keypoints do
			table.insert(
				numberSequenceKeypoints,
				(NumberSequenceKeypoint.new(keypoint.Time, keypoint.Value * 0.5, keypoint.Envelope))
			)
		end

		v2.Size = NumberSequence.new(numberSequenceKeypoints)
	end

	local v2 = Animation.new({
		IgnorePriority = true,
		Track = model.Animations.StaffIdle,
		Target = model.AnimationController
	})

	local v3 = Animation.new({
		IgnorePriority = true,
		Track = model.Animations.JumpLoop,
		Target = model.AnimationController
	})

	function self.FacePos(p, p2)
		local _identity = CFrame.identity
		local cframe2

		if p then
			cframe2 = CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
		else
			cframe2 = cframe - cframe.Position + humanoidRootPart.Position
		end

		TweenService:Create(
			self.Model.HumanoidRootPart,
			TweenInfo.new(
				(p2 == nil or not p2) and 0.5 or p2,
				Enum.EasingStyle.Sine,
				Enum.EasingDirection.Out,
				0,
				false,
				0
			),
			{ CFrame = cframe2 }
		):Play()
	end

	local function spike(item, p, p2)
		local clone2 = Krampus.GroundShards:Clone()

		clone2.CFrame = CFrame.new(item + Vector3.new(0, p2, 0))
		local cframe2 = clone2.CFrame

		clone2.Size = Vector3.new(0, 0, 0)

		local vector3 = Vector3.new(p, p / 4, p)

		clone2.Parent = workspace.Trash
		TweenService:Create(clone2, TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
			Size = vector3
		}):Play()
		TweenService:Create(clone2, TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
			CFrame = cframe2
		}):Play()
		EmitterManager.Emit("IceExplosion", CFrame.new(item))
		EmitterManager.Emit("IcicleExplosion", CFrame.new(item))
		Shaker:Shake({ 1.3, 20.5, 0.1, 1 }, 0.3, 0.2)

		TimescaleUtilities.Delay(0.6, function()
			TweenService:Create(
				clone2,
				TweenInfo.new(0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 1 }
			):Play()
			self:Delay(0.4)
			clone2:Destroy()
		end)
	end

	self.Executables = {
		Death = function()
			Animation.new({
				IgnorePriority = true,
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			}):Play()
		end,
		SlamAnimation = function()
			Animation.new({
				IgnorePriority = true,
				Track = self.Model.Animations.Stomp,
				Target = self.Model.AnimationController
			}):Play()
		end,
		SlamStaff = function()
			Animation.new({
				IgnorePriority = true,
				Track = self.Model.Animations.StaffSlam,
				Target = self.Model.AnimationController
			}):Play()
		end,
		EquipStaff = function()
			for _, v4 in emitters do
				v4.Enabled = true
			end

			Animation.new({
				IgnorePriority = true,
				Track = self.Model.Animations.StaffEquip,
				Target = self.Model.AnimationController
			}):Play()
			v2:Play()
		end,
		UnequipStaff = function()
			for _, v4 in emitters do
				v4.Enabled = false
			end

			Animation.new({
				IgnorePriority = true,
				Track = self.Model.Animations.StaffUnequip,
				Target = self.Model.AnimationController
			}):Play()
			v2:Stop()
		end,
		Rage = function()
			Animation.new({
				IgnorePriority = true,
				Track = self.Model.Animations.Rage,
				Target = self.Model.AnimationController
			}):Play()

			self.Model.Eyes.Transparency = 1
			local children2 = self.Model.Accessory.Rage:GetChildren()

			for _, part in pairs(children2) do
				if part:IsA("BasePart") then
					TweenService:Create(
						part,
						TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
						{ Transparency = 0 }
					):Play()
				end
			end

			self:Delay(1.5)

			self.Model.Helmet.Transparency = 1
			self.Model.HumanoidRootPart.Break:Play()

			self:Delay(1.3)

			self.Model.HumanoidRootPart.Scream:Play()

			self:Delay(3.8)

			task.spawn(function()
				local rageWalk = self.Model.Animations.RageWalk
				local track = self.Model.AnimationController:LoadAnimation(rageWalk)
				self.WalkTrack:Stop()
				self.WalkTrack = track

				while self.WalkTrack.Length == 0 do
					task.wait()
				end

				self:AdjustWalkSpeed()
			end)
		end,
		SpawnTarget = function(p, p2)
			local scalar = GameState.Paths[self.PathTeam][p]:GetScalar(p2)
			clone = Krampus.Target:Clone()
			clone.CFrame = CFrame.new(scalar)

			local size = clone.Size
			clone.Size = Vector3.new(0, 0, 0)
			clone.Transparency = 1

			clone.Parent = workspace.Trash

			spr.target(clone, 1, 1, { Size = size, Transparency = 0 })
		end,
		JumpStart = function()
			Animation.new({
				IgnorePriority = true,
				Track = self.Model.Animations.JumpStart,
				Target = self.Model.AnimationController
			}):Play()
			v3:Play()
		end,
		JumpEnd = function()
			Animation.new({
				IgnorePriority = true,
				Track = self.Model.Animations.JumpEnd,
				Target = self.Model.AnimationController
			}):Play()
			v3:Stop()
		end,
		Jump = function(pathName, p, p2, p3, p4)
			local position = self.Model:GetPivot().Position
			local v4 = self.LastPosition.Y - position.Y
			local v5 = GameState.Paths[self.PathTeam][pathName]:GetScalar(p) + Vector3.new(0, v4 + 3, 0)

			self.PathName = pathName
			ItemDrop.Drop(position, v5, self.Model, p4, p2, p3, function(_: number)
				local cframe2 = CFrame.lookAt(position, v5)

				return cframe2 - cframe2.Position
			end):andThen(function()
				if clone then
					clone:Destroy()
				end

				self.PathDistance *= 2
				self:RefreshPath()
				self.LastPosition = self.Position
			end)
		end,
		Slam = function(position, duration, p)
			local clone2 = ReplicatedStorage.Assets.Effects.Mob.SonicBoom:Clone()
			clone2.CFrame = CFrame.new(self.LastPosition) + self.Model.HumanoidRootPart.Node.WorldPosition
			clone2.Orientation = Vector3.new(90, -90, 0)

			SoundService:PlayLocalSound(humanoidRootPart.Stomp)

			clone2.Parent = workspace.CurrentCamera
			local vector3 = Vector3.new(p * duration, p * duration, 0.1)
			TweenService:Create(
				clone2,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = vector3, Transparency = 1 }
			):Play()
			TimescaleUtilities.Delay(duration, function()
				clone2:Destroy()
			end)
			Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
			EmitterManager.Emit("WindExplosion", CFrame.new(position), p * duration / 4)
		end,
		Face = function(p, p2)
			self.FacePos(p, p2)
		end,
		Slash = function(p, items, p2)
			for _, item in pairs(items) do
				if item ~= nil then
					spike(item, p, 0.5)
				end

				if p2 then
					self:Delay(p2)
				end
			end
		end,
		SnowstormStart = function()
			Animation.new({
				IgnorePriority = true,
				Track = self.Model.Animations.Snowstorm,
				Target = self.Model.AnimationController
			}):Play()
		end,
		SnowstormEnd = function()
			Animation.new({
				IgnorePriority = true,
				Track = self.Model.Animations.Snowstorm,
				Target = self.Model.AnimationController
			}):Play()
		end,
		SummonStart = function()
			v = not v

			if v then
				Animation.new({
					IgnorePriority = true,
					Track = self.Model.Animations.SummonLeft,
					Target = self.Model.AnimationController
				}):Play()
			else
				Animation.new({
					IgnorePriority = true,
					Track = self.Model.Animations.SummonRight,
					Target = self.Model.AnimationController
				}):Play()
			end
		end,
		EvilGiftThrow = function(vector3: Vector3, p: number, p2: number, p3: number)
			local position = self.Model.HumanoidRootPart.Position
			local clone2 = Krampus.EvilGift:Clone()
			clone2:PivotTo(CFrame.new(position))
			clone2.Parent = workspace.Trash

			local v4 = { scale = 0 }

			EmitterManager.Emit("SnowExplosionSmall", CFrame.new(position), 1)

			spr.target(v4, 1, 2, { scale = 0.5 })

			ItemDrop.Drop(clone2:GetPivot().Position, vector3, clone2, p3, p, p2, function(p4)
				clone2:ScaleTo((math.clamp(v4.scale, 0.001, 1e999)))
				return CFrame.Angles(p4, 0, 0)
			end):andThen(function(position2: Vector3)
				if not position2 then
					return
				end

				Shaker:Shake({ 0.3, 20.5, 0.1, 0.2 }, 0.5, 0.5)
				EmitterManager.Emit("GiftRPGExplosion", CFrame.lookAt(position2, position))
				EmitterManager.Emit("CakeExplosion", CFrame.new(position2))
			end):finally(function()
				clone2:Destroy()
			end)
		end,
		SnowstormIcicleDrop = function(position: Vector3, position2: Vector3, duration: number)
			local clone2 = children[random:NextInteger(1, #children)]:Clone()
			local size = clone2.Size

			clone2.Size = Vector3.new(0, 0, 0)

			TweenService:Create(clone2, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Size = size * 0.4
			}):Play()

			clone2:PivotTo(CFrame.new(position))
			EmitterManager.Emit("SnowExplosionSmall", CFrame.new(position))
			EmitterManager.Emit("Storm", CFrame.new(position), 0.5)
			clone2.Parent = workspace.Trash
			local tween = TweenService:Create(
				clone2,
				TweenInfo.new(duration, Enum.EasingStyle.Back, Enum.EasingDirection.In),
				{ Position = position2 }
			)

			tween:Play()
			tween.Completed:Wait()
			EmitterManager.Emit("IcicleExplosion", CFrame.new(position2))
			Shaker:Shake({ 1.3, 20.5, 0.1, 1 }, 0.3, 0.2)
			clone2:Destroy()
		end
	}

	function self.OnStepFunction(p)
		if clone then
			clone.CFrame *= CFrame.Angles(0, p * 2, 0)
		end
	end
end

return Animator