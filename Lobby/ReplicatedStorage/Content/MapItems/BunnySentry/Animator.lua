local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local v = {
	randomVoices = { 111793673318356, 108162443076353, 91244920562434 },
	shoots = { 100450242498781, 111149984323555 },
	popOut = 72689608727399,
	jump = 125947194393049
}

local function BunnyInitialize(folder, p, object)
	return {
		["maid"] = Maid.new(),
		Destroy = function(self)
			self.maid:Sweep()
			task.defer(function()
				self.mainBone.CFrame = self.boneCFrame
				self.animations.Open:Stop()
				self.animations.Idle:Stop()
			end)
		end,
		LoadAnimations = function(self)
			self.animations = {}

			for _, child in folder.Animations:GetChildren() do
				local v2 = Animation.new({
					Track = child,
					Target = folder.AnimationController.Animator,
					IgnorePriority = true,
					Preload = true
				})

				self.animations[child.Name] = v2
			end

			self.animations.Closed:Play()
		end,
		Initialize = function(self)
			self:LoadAnimations()
			self.sounds = {}
			self.barrel = 0

			self.shootEffects = {}

			for _, descendant in folder:GetDescendants() do
				if descendant.Name == "Shoot2" or descendant.Name == "Shoot" then
					self.shootEffects[descendant.Name] = descendant
				end
			end

			for k, v2 in v do
				if typeof(v2) == "table" then
					for _, v3 in v2 do
						local v4 = {
							SoundId = "rbxassetid://" .. v3,
							Name = k,
							Parent = folder.MainBody.Root.LowerSpring,
							Volume = 0.28,
							SoundGroup = 0
						}

						local SoundService = game:GetService("SoundService")
						v4.SoundGroup = SoundService.Towers
						local create = Create("Sound", v4)

						if not self.sounds[k] then
							self.sounds[k] = {}
						end

						table.insert(self.sounds[k], create)
					end
				else
					local v3 = {
						SoundId = "rbxassetid://" .. v2,
						Name = k,
						Parent = folder.MainBody.Root.LowerSpring,
						Volume = 0.28,
						SoundGroup = 0
					}

					local SoundService = game:GetService("SoundService")
					v3.SoundGroup = SoundService.Towers
					local create = Create("Sound", v3)

					self.sounds[k] = create
				end
			end

			self.mainBone = folder.MainBody.Root.LowerSpring
			self.boneCFrame = self.mainBone.CFrame
			self.position = folder.MainBody:GetPivot().Position

			self.defaultCFrame = self.mainBone.WorldCFrame

			self.animations.Open:Play()
			self.animations.Idle:Play()
			self.animations.Closed:Stop()

			self.sounds.popOut:Play()

			self.mainBone.CFrame *= CFrame.new(0, 10, 0)

			if object:WaitForState("State") == "Death" then
				self.mainBone.WorldCFrame = self.defaultCFrame
				self.animations.JumpLoop:Stop(0)
				self.animations.Closed:Play(0)
				self.animations.Open:Stop()
				self.animations.Idle:Stop()
			end

			warn(object)

			object:GetStateChangedSignal("State"):Connect(function(p2)
				if p2 == "Reset" then
					self.mainBone.CFrame = self.boneCFrame
					self.animations.Open:Stop()
					self.animations.Idle:Stop()
				end
			end)

			self.maid:Mark(RunService.Heartbeat:Connect(function(_)
				if self.sacrificing then
					return
				end

				self:UpdateModel()
			end))

			self.Executables = {
				LaunchAttack = function(data)
					self.sacrificing = true

					self.face = CFrame.new(
						self.mainBone.WorldPosition,
						(Vector3.new(data.endPosition.X, self.mainBone.WorldPosition.Y, data.endPosition.Z))
					) * CFrame.Angles(0, 3.141592653589793, 0)
					self.mainBone.WorldCFrame = self.face

					self.sounds.jump:Play()
					self.animations.Jump:Play()
					TimescaleUtilities.Wait(0.6)

					self.sounds.randomVoices[math.random(1, #self.sounds.randomVoices)]:Play()
					self.animations.JumpLoop:Play()
					self.animations.Jump:Stop()

					local part = Instance.new("Part")

					local heartbeatConnection = RunService.Heartbeat:Connect(function(_)
						self.mainBone.WorldCFrame = part.CFrame
					end)

					ItemDrop.Drop(
						data.startPosition,
						data.endPosition,
						part,
						data.dtMultiplier,
						data.gravity,
						data.velocity,
						function(_, p2, p3)
							return CFrame.lookAt(p3, p2).Rotation * CFrame.Angles(-1.5707963267948966, 3.141592653589793, 0)
						end
					):andThen(function()
						EffectsController.BigExplosion(data.endPosition + Vector3.new(0, 6, 0), 20)

						heartbeatConnection:Disconnect()
						part:Destroy()
						self.mainBone.WorldCFrame = self.defaultCFrame
						self.animations.JumpLoop:Stop(0)
						self.animations.Closed:Play(0)
						self.animations.Open:Stop()
						self.animations.Idle:Stop()
					end)
				end
			}

			warn("BunnyInitialize")
		end,
		Step = function(object2, _)
			if object2.sacrificing then
				return
			end

			local target = object2:FindTarget()

			if target then
				local position = target.Model.PrimaryPart.Position
				object2.face = CFrame.new(
					object2.mainBone.WorldPosition,
					(Vector3.new(position.X, object2.mainBone.WorldPosition.Y, position.Z))
				) * CFrame.Angles(0, 3.141592653589793, 0)

				object2.barrel += 1

				if object2.barrel > 1 then
					object2.barrel = 0
				end

				if object2.barrel == 0 then
					EmitterManager.manualEmit(object2.shootEffects.Shoot)
					object2.animations.ShootRight:Play()
				else
					EmitterManager.manualEmit(object2.shootEffects.Shoot2)
					object2.animations.ShootLeft:Play()
				end

				object2.sounds.shoots[math.random(1, #object2.sounds.shoots)]:Play()
			end

			TimescaleUtilities.Wait(p.Cooldown)
		end,
		UpdateModel = function(self)
			if self.face then
				self.mainBone.WorldCFrame = self.face
			end
		end
	}
end

return { new = BunnyInitialize }