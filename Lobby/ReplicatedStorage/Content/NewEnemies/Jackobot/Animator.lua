local ReplicatedStorage = game:GetService("ReplicatedStorage")

local jackoBot = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Mob"):WaitForChild("JackoBot")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local DialogController = require(ReplicatedStorage.Client.Controllers.Shared.DialogController)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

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

	self.bulletEffect = nil
	self.gunFiring = false
	self.minigunRadius = 3

	local model = self.Model

	local humanoidRootPart = model.HumanoidRootPart
	local v3 = {}
	local v4 = 1
	local v5 = 0.2
	local v6 = 1
	local v7 = Vector3.new(0, 0, 0)
	local v8 = 0
	local v9 = 0
	local v10 = 0

	for _, attachment in model.Minigun:GetChildren() do
		if attachment:IsA("Attachment") then
			table.insert(v3, attachment)
		end
	end

	local attachment = Instance.new("Attachment")
	local attachment2 = Instance.new("Attachment")

	local cannonIK = model.AnimationController.CannonIK
	local minigunIK = model.AnimationController.MinigunIK

	cannonIK.Target = attachment
	minigunIK.Target = attachment2
	cannonIK.Weight = 0
	minigunIK.Weight = 0
	cannonIK.Enabled = true
	minigunIK.Enabled = true

	local worldCFrame = CFrame.identity
	local worldCFrame2 = CFrame.identity

	attachment.Parent = workspace.Terrain
	attachment2.Parent = workspace.Terrain

	self.Maid:Mark(function()
		attachment:Destroy()
		attachment2:Destroy()

		if self.bulletEffect then
			task.spawn(function()
				self:Delay(1)
				self.bulletEffect:Destroy()
			end)
		end
	end)

	function self.MinigunVisuals()
		local rightLowerArm = self.Model:WaitForChild("RightLowerArm")
		local v11 = rightLowerArm:WaitForChild("End")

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

			local v12 = math.sin(serverTimeNow * v4) * v5
			local v13 = math.cos(serverTimeNow * v6) * v5
			local vector3 = Vector3.new(position.X, v7.Y, position.Z)

			local cframe = CFrame.lookAt(vector3, v7)
			local magnitude = (v7 - vector3).Magnitude
			local v14 = 1 + v5 / magnitude
			local worldPosition = vector3 + (cframe * CFrame.Angles(0, v12 * v14, v13 * v14)).LookVector * magnitude

			if self.bulletEffect then
				self.bulletEffect.CFrame = CFrame.new(worldPosition) * CFrame.Angles(0, 1.5707963267948966, -1.5707963267948966)
				v11.WorldPosition = worldPosition

				local lerped = model.HumanoidRootPart.CFrame:PointToWorldSpace(Vector3.new(2.2305374, -1.130405, -1.2862158)):Lerp(
					worldPosition,
					0.1
				)
				worldCFrame = CFrame.lookAt(lerped, worldPosition) * CFrame.Angles(1.5707963267948966, 0, 0)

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
		v8 = lerp(v8, v9, p * 10) -- inferred equivalent call

		model.Minigun.Spin.PlaybackSpeed = math.clamp(v8 / 50, 0.2, 1) * GameState.TimeScale
		model.Minigun.Spin.Volume = math.clamp(v8 / 50, 0, 1)

		spr.target(attachment2, 0.5, 4, { WorldCFrame = worldCFrame })

		spr.target(attachment, 0.5, 4, { WorldCFrame = worldCFrame2 })

		self.MinigunVisuals()
	end

	function self.StepAnimations(p)
		v10 += v8 * p
		v10 %= 6.283185307179586

		model.RightLowerArm.Minigun.Transform = CFrame.Angles(0, 0, v10)
	end

	function self.Intro()
		for _, v11 in pairs({
			{
				Speaker = "Narrator",
				Emotion = "Announcing",
				Text = "Hey now… Be gentle with Jack-O-Bot, we don’t have any more actors on standby—... Welp, auditions are now officially open!",
				Voice = 15228964778
			}
		}) do
			DialogController.Queue(v11)
		end
	end

	function self.Outro()
		for _, v11 in pairs({
			{
				Speaker = "Narrator",
				Emotion = "Neutral",
				Text = "Sooo.. that explains it all, huh? The Umbra sent the Jack-o-bot all those years ago to do her bidding… The more you know!",
				Voice = 15228965047
			}
		}) do
			DialogController.Queue(v11)
		end
	end

	self.Executables = {
		Gun = function(flag: boolean, vector3: Vector3, minigunRadius: number, p: number, p2: number, p3: number, p4: number)
			if minigunRadius then
				self.minigunRadius = minigunRadius
			end

			if vector3 then
				v7 = vector3
			end

			if p2 and p3 and p4 then
				v4 = p2
				v6 = p3
				v5 = p4
			end

			if flag then
				v.minigunStart:Play()
				v.minigunStart.Controller.Stopped:Once(function()
					v.minigunLoop:Play()
				end)
				v9 = 50

				model.Minigun.Start:Play()
				model.Minigun.Spin:Play()

				local pointToWorldSpace = CFrame.new(
					humanoidRootPart.CFrame.Position,
					(Vector3.new(vector3.X, humanoidRootPart.Position.Y, vector3.Z))
				):PointToWorldSpace(Vector3.new(2.2305374, -1.130405, -1.2862158))
				worldCFrame = CFrame.lookAt(pointToWorldSpace, vector3) * CFrame.Angles(1.5707963267948966, 0, 0)
				attachment2.WorldCFrame = CFrame.new(pointToWorldSpace) * CFrame.Angles(1.5707963267948966, 0, 0)

				TweenService:Create(minigunIK, TweenInfo.new(1), { Weight = 1 }):Play()

				if p then
					self:Delay(p)
				end

				self.gunFiring = true
				model.Minigun.Fire:Play()
			else
				self.gunFiring = false
				v.minigunLoop:Stop()
				v.minigunEnd:Play()
				v9 = 0

				model.Minigun.Slow:Play()
				model.Minigun.Spin:Stop()
				model.Minigun.Fire:Stop()

				TweenService:Create(minigunIK, TweenInfo.new(0.6), { Weight = 0 }):Play()
			end
		end,
		LookAt = function(p, value)
			local v11 = value or 0.5

			if p then
				local cframe = CFrame.new(
					humanoidRootPart.CFrame.Position,
					(Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z))
				)
				self.oldDir = humanoidRootPart.CFrame
				TweenService:Create(
					self.Model.HumanoidRootPart,
					TweenInfo.new(v11, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
					{ CFrame = cframe }
				):Play()
			elseif self.oldDir ~= nil then
				TweenService:Create(
					self.Model.HumanoidRootPart,
					TweenInfo.new(v11, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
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
					TweenService:Create(cannonIK, TweenInfo.new(0.5), { Weight = 1 }):Play()
				end)
			else
				v2.cannonIdle:Stop()
				v2.cannonEnd:Play()

				TweenService:Create(cannonIK, TweenInfo.new(0.5), { Weight = 0 }):Play()
			end
		end,
		Shoot = function(vector3: Vector3, p: number, data, p2: number)
			local start = self.Model:WaitForChild("LeftLowerArm"):WaitForChild("Start")

			local lerped = model.HumanoidRootPart.CFrame:PointToWorldSpace(Vector3.new(-2.575714, 0, 0.010467529)):Lerp(
				vector3,
				0.1
			)
			worldCFrame2 = CFrame.lookAt(lerped, vector3) * CFrame.Angles(1.5707963267948966, 0, 0)

			self:Delay(p2)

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
					local v11 = CFrame.lookAt(p4, p5) * CFrame.Angles(number + p3, 0, 0)
					return v11 - v11.Position
				end
			):andThen(function(p3)
				clone:Destroy()

				EmitterManager.Emit("BileExplosion", CFrame.new(p3 or vector3), p)
				Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
			end)
		end,
		Death = function()
			local v11 = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v11:Play()

			local smoke = self.Model.Torso:WaitForChild("Smoke")
			local spread = self.Model.Torso:WaitForChild("Spread")

			smoke.Enabled = true
			spread.Enabled = true

			task.spawn(function()
				self.Outro()
			end)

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

					self:Delay(number)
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

					local v12 = self.Model.HumanoidRootPart.Position + vector3
					EmitterManager.Emit("ImpactExplosion", CFrame.new(v12), Random.new():NextNumber(2, 3))

					Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
					self:Delay(Random.new():NextNumber(0.1, 0.25))
				end
			end)

			task.defer(function()
				while v11.Controller.Length == 0 do
					task.wait()
				end

				self:Delay(v11.Controller.Length * 0.95)
				v11.Controller:AdjustSpeed(0)
			end)
		end
	}

	self.Intro()
end

return Animator