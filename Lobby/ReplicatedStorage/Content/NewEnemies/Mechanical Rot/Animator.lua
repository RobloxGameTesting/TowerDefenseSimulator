local ReplicatedStorage = game:GetService("ReplicatedStorage")

local jackoBot = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Mob"):WaitForChild("JackoBot")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
require(ReplicatedStorage.Shared.Modules.spr)

local Animator = {}
Animator.__index = Animator

local children = jackoBot:WaitForChild("Pumpkins"):GetChildren()

local function lerp(p, p2, p3) -- 1 equivalent call inferred from this helper
	return p + (p2 - p) * p3
end

function Animator:Initialize()
	local v = {
		minigunStart = self.Model.Animations.MinigunStart,
		minigunLoop = self.Model.Animations.MinigunLoop,
		minigunEnd = self.Model.Animations.MinigunEnd
	}

	local v2 = {
		cannonStart = self.Model.Animations.CannonIntro,
		cannonIdle = self.Model.Animations.CannonIdle,
		cannonEnd = self.Model.Animations.CannonEnd,
		cannonFire = self.Model.Animations.CannonFire
	}

	for k, track in pairs(v) do
		v[k] = Animation.new({ Track = track, Target = self.Model.AnimationController })
	end

	for k, track in pairs(v2) do
		v2[k] = Animation.new({ Track = track, Target = self.Model.AnimationController })
	end

	local v3 = Animation.new({
		Track = self.Model.Animations.LaughLoop,
		Target = self.Model.AnimationController
	})

	self.bulletEffect = nil
	self.gunFiring = false
	self.minigunRadius = 3

	local model = self.Model

	local humanoidRootPart = model.HumanoidRootPart
	local v4 = {}
	local v5 = 1
	local v6 = 0.2
	local v7 = 1
	local v8 = Vector3.new(0, 0, 0)
	local v9 = 0
	local v10 = 0
	local v11 = 0

	for _, attachment in model.Minigun:GetChildren() do
		if attachment:IsA("Attachment") then
			table.insert(v4, attachment)
		end
	end

	self.Maid:Mark(function()
		if self.bulletEffect then
			task.spawn(function()
				TimescaleUtilities.Wait(1)
				self.bulletEffect:Destroy()
			end)
		end
	end)

	function self.MinigunVisuals()
		local rightLowerArm = self.Model:WaitForChild("RightLowerArm")
		local v12 = rightLowerArm:WaitForChild("End")

		for _, effect in pairs(rightLowerArm.Start:GetChildren()) do
			if effect:IsA("ParticleEmitter") or effect:IsA("Beam") then
				effect.Enabled = self.gunFiring
			end
		end

		if self.gunFiring then
			local serverTimeNow = workspace:GetServerTimeNow()
			local position = self.Model.HumanoidRootPart.Position

			if self.bulletEffect == nil then
				self.bulletEffect = jackoBot:WaitForChild("BulletRain"):Clone()
				self.bulletEffect.Size = Vector3.new(0.2, self.minigunRadius * 1.8, self.minigunRadius * 1.8)
				self.bulletEffect.Parent = workspace.CurrentCamera
			end

			local v13 = math.sin(serverTimeNow * v5) * v6
			local v14 = math.cos(serverTimeNow * v7) * v6
			local vector3 = Vector3.new(position.X, v8.Y, position.Z)

			local cframe = CFrame.lookAt(vector3, v8)
			local magnitude = (v8 - vector3).Magnitude
			local v15 = 1 + v6 / magnitude
			local worldPosition = vector3 + (cframe * CFrame.Angles(0, v13 * v15, v14 * v15)).LookVector * magnitude

			if self.bulletEffect then
				self.bulletEffect.CFrame = CFrame.new(worldPosition) * CFrame.Angles(0, 1.5707963267948966, -1.5707963267948966)
				v12.WorldPosition = worldPosition

				model.HumanoidRootPart.CFrame:PointToWorldSpace(Vector3.new(2.2305374, -1.130405, -1.2862158)):Lerp(
					worldPosition,
					0.1
				)

				for _, emitter in pairs(self.bulletEffect:GetChildren()) do
					if not emitter:IsA("ParticleEmitter") then
						continue
					end

					local emitCount = emitter:GetAttribute("EmitCount")

					if emitCount then
						emitter:Emit(emitCount)
					end
				end
			end
		end
	end

	function self.OnStepFunction(p)
		v9 = lerp(v9, v10, p * 10) -- inferred equivalent call

		model.Minigun.Spin.PlaybackSpeed = math.clamp(v9 / 50, 0.2, 1) * GameState.TimeScale
		model.Minigun.Spin.Volume = math.clamp(v9 / 50, 0, 1)

		self.MinigunVisuals()
	end

	function self.StepAnimations(p)
		v11 += v9 * p
		v11 %= 6.283185307179586

		model.RightLowerArm.Minigun.Transform = CFrame.Angles(0, 0, v11)
	end

	self.Executables = {
		Gun = function(flag: boolean, vector3: Vector3, minigunRadius: number, p: number, p2: number, p3: number, p4: number)
			if minigunRadius then
				self.minigunRadius = minigunRadius
			end

			if vector3 then
				v8 = vector3
			end

			if p2 and p3 and p4 then
				v5 = p2
				v7 = p3
				v6 = p4
			end

			if flag then
				v.minigunStart:Play()
				v.minigunStart.Controller.Stopped:Once(function()
					v.minigunLoop:Play()
				end)
				v10 = 50

				model.Minigun.Start:Play()
				model.Minigun.Spin:Play()

				if p then
					TimescaleUtilities.Wait(p)
				end

				self.gunFiring = true
				model.Minigun.Fire:Play()
			else
				self.gunFiring = false
				v.minigunLoop:Stop()
				v.minigunEnd:Play()
				v10 = 0

				model.Minigun.Slow:Play()
				model.Minigun.Spin:Stop()
				model.Minigun.Fire:Stop()
			end
		end,
		Summon = function()
			v3:Play()
			model.Head.Laugh:Play()
		end,
		Unsummon = function()
			v3:Stop()
		end,
		LookAt = function(p, value)
			local v12 = value or 0.5

			if p then
				local cframe = CFrame.new(
					humanoidRootPart.CFrame.Position,
					(Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z))
				)
				self.oldDir = humanoidRootPart.CFrame
				TweenService:Create(
					self.Model.HumanoidRootPart,
					TweenInfo.new(v12, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
					{ CFrame = cframe }
				):Play()
			elseif self.oldDir ~= nil then
				TweenService:Create(
					self.Model.HumanoidRootPart,
					TweenInfo.new(v12, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
					{ CFrame = self.oldDir }
				):Play()
				self.oldDir = nil
			end
		end,
		ShootState = function(flag: boolean)
			if flag then
				v2.cannonStart:Play()
				v2.cannonStart.Controller.Stopped:Once(function()
					v2.cannonIdle:Play()
				end)
			else
				v2.cannonIdle:Stop()
				v2.cannonEnd:Play()
			end
		end,
		Shoot = function(vector3: Vector3, p: number, data, p2: number)
			local start = self.Model:WaitForChild("LeftLowerArm"):WaitForChild("Start")

			TimescaleUtilities.Wait(p2)

			v2.cannonFire:Play()

			for _, child in pairs(start:GetChildren()) do
				if child:IsA("ParticleEmitter") then
					local emitCount = child:GetAttribute("EmitCount")

					if emitCount then
						child:Emit(emitCount)
					end
				elseif child:IsA("Sound") then
					child:Play()
				end
			end

			local clone = children[Random.new():NextInteger(1, #children)]:Clone()
			clone.Anchored = true
			clone.Parent = workspace.CurrentCamera
			local number = Random.new():NextNumber()
			ItemDrop.Drop(
				start.WorldPosition,
				vector3,
				clone,
				data.dtMultiplier,
				data.gravity,
				data.velocity,
				function(p3, p4, p5)
					local v12 = CFrame.lookAt(p4, p5) * CFrame.Angles(number + p3, 0, 0)
					return v12 - v12.Position
				end
			):andThen(function(p3)
				clone:Destroy()

				EmitterManager.Emit("BileExplosion", CFrame.new(p3 or vector3), p)
				Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
			end)
		end,
		Death = function()
			local v12 = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v12:Play()

			local smoke = self.Model.Torso:WaitForChild("Smoke")
			local spread = self.Model.Torso:WaitForChild("Spread")

			smoke.Enabled = true
			spread.Enabled = true

			task.spawn(function()
				local colorsByPart = {}
				local count = 0
				local total = 0

				for _, part in pairs(self.Model:GetDescendants()) do
					if part:IsA("BasePart") and part.Material == Enum.Material.Neon then
						colorsByPart[part] = part.Color
					end
				end

				repeat
					local number = Random.new():NextNumber(0.05, 0.15)

					for k, color in pairs(colorsByPart) do
						if count % 2 == 0 then
							k.Color = Color3.new(47 / 255, 34 / 255, 39 / 255)
						else
							k.Color = color
						end
					end

					TimescaleUtilities.Wait(number)
					total += number
					count += 1
				until total >= 4 and count % 2 ~= 0

				spread.Enabled = false
				local extentsSize = self.Model:GetExtentsSize()

				for _ = 1, Random.new():NextInteger(8, 12) do
					local vector3 = Vector3.new(
						Random.new():NextNumber(-extentsSize.X / 2, extentsSize.X / 2),
						Random.new():NextNumber(-extentsSize.Y / 3, extentsSize.Y / 3),
						Random.new():NextNumber(-extentsSize.Z / 2, extentsSize.Z / 2)
					)

					local v13 = self.Model.HumanoidRootPart.Position + vector3
					EmitterManager.Emit("ImpactExplosion", CFrame.new(v13), Random.new():NextNumber(2, 3))

					Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
					TimescaleUtilities.Wait(Random.new():NextNumber(0.1, 0.25))
				end
			end)

			task.defer(function()
				while v12.Controller.Length == 0 do
					task.wait()
				end

				TimescaleUtilities.Wait(v12.Controller.Length * 0.95)
				v12.Controller:AdjustSpeed(0)
			end)
		end
	}
end

return Animator