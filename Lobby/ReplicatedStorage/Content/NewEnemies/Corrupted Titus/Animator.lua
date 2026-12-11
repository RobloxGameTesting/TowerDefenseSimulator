local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local Animator = {}

Animator.__index = Animator

function Animator:Initialize()
	local v = self.Stats.DifficultyIntro and self.Stats.DifficultyIntro[GameState.Difficulty]

	if v then
		local createdAt = self.Replicator:Get("CreatedAt")

		if createdAt then
			local v2 = 1 / (self.StateScale or 1)
			local v3 = ServerTicks.getTime() - (createdAt + v.GrowDelay)

			if v3 < v.GrowDuration and v2 < 1 then
				local scale = nil
				local y = nil
				local renderSteppedConnection = nil
				renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
					if not self.Model.Parent then
						renderSteppedConnection:Disconnect()
						return
					end

					if not scale then
						scale = self.Model:GetScale()
						y = self.ScalePositionOffset.Y
					end

					v3 += dt * GameState.TimeScale
					local v4 = math.clamp(v3 / v.GrowDuration, 0, 1)
					local value = TweenService:GetValue(v4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

					local v5 = v2 + (1 - v2) * value

					self.Model:ScaleTo(scale * v5)
					self.ScalePositionOffset = Vector3.new(1, y * v5, 1)

					if v4 >= 1 then
						self.Model:ScaleTo(scale)
						self.ScalePositionOffset = Vector3.new(1, y, 1)
						renderSteppedConnection:Disconnect()
					end
				end)

				self.Maid:Mark(renderSteppedConnection)
			end
		end

		if v.FootstepShake then
			local footstepShake = v.FootstepShake
			local v2 = createdAt and createdAt + v.GrowDelay + v.GrowDuration
			local v3 = v2 == nil
			local v4 = nil
			local v5 = nil
			local renderSteppedConnection = nil
			renderSteppedConnection = RunService.RenderStepped:Connect(function()
				if not (self.Model.Parent and self.Model.PrimaryPart) then
					renderSteppedConnection:Disconnect()
					return
				end

				if not v3 then
					if v2 <= ServerTicks.getTime() then
						v3 = true
					else
						return
					end
				end

				local walkTrack = self.WalkTrack

				if not walkTrack or not walkTrack.IsPlaying or walkTrack.Length <= 0 then
					v5 = nil
					return
				end

				local v6 = walkTrack.TimePosition / walkTrack.Length

				if walkTrack == v4 then
					if v5 then
						local flag = false

						for _, stepPhas in footstepShake.StepPhases do
							if v5 <= v6 then
								if v5 < stepPhas and stepPhas <= v6 then
									flag = true
									break
								end
							elseif v5 < stepPhas or stepPhas <= v6 then
								flag = true
								break
							end
						end

						if flag then
							Shaker:Shake({ footstepShake.Intensity, 10, 0.1, 1 }, 0.1, 0.25, {
								position = self.Model.PrimaryPart.Position,
								radius = footstepShake.Radius
							})
						end
					end
				else
					v4 = walkTrack
				end

				v5 = v6
			end)

			self.Maid:Mark(renderSteppedConnection)
		end
	end

	self._animations = {}
	self._beams = {}

	self._animationFunctions = {
		VoidStream = function()
			self.Model.HumanoidRootPart.Laser:Play()

			self._animations.VoidStreamIntro:Play()
			self._animations.VoidStreamLoop:Play()
		end,
		VoidStreamStop = function()
			self._animations.VoidStreamOutro:Play()
			self._animations.VoidStreamLoop:Stop()
		end,
		DarkDecoy = function()
			self.Model.HumanoidRootPart.Summon:Play()
			self._animations.SummonIntro:Play()
			self._animations.SummonLoop:Play()
		end,
		DarkDecoyStop = function()
			self._animations.SummonOutro:Play()
			self._animations.SummonLoop:Stop()
		end
	}

	local animator = self.Model.AnimationController.Animator

	for _, child in self.Model.Animations:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true
		})
	end

	local v2 = self.Replicator:Get("Health")
	local thread = nil

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Health"):Connect(function(p)
		if v2 < p then
			if thread then
				task.cancel(thread)
			end

			thread = task.spawn(function()
				for _, emitter in self.Model.BossHeal:GetDescendants() do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = true
					end
				end

				TimescaleUtilities.Wait(2)

				for _, emitter in self.Model.BossHeal:GetDescendants() do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end
			end)
		end

		v2 = p
	end))

	self.Executables = {
		Death = function()
			self.Model.HumanoidRootPart.Death:Play()

			for _, animation in self._animations do
				animation:Stop()
			end

			self._animations.Death:Play()
		end,
		CleanBeams = function()
			for _, beam in self._beams do
				beam:Destroy()
			end

			table.clear(self._beams)
		end,
		Face = function(p)
			local cframe = CFrame.new(
				self.Model.HumanoidRootPart.Position,
				(Vector3.new(p.X, self.Model.HumanoidRootPart.Position.Y, p.Z))
			)

			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ CFrame = cframe }
			):Play()
		end,
		MainEffect = function(enabled)
			for _, descendant in self.Model.MainEffect:GetDescendants() do
				if descendant:IsA("ParticleEmitter") or descendant:IsA("Light") then
					descendant.Enabled = enabled
				end
			end
		end,
		Flash = function()
			for _, descendant in self.Model.Hand.Activate:GetDescendants() do
				if descendant:IsA("Light") then
					descendant.Brightness = 16
					TimescaleUtilities.Delay(0.1, function()
						TweenService:Create(
							descendant,
							TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
							{ Brightness = 0 }
						):Play()
					end)
				elseif descendant:IsA("ParticleEmitter") then
					local emitDelay = descendant:GetAttribute("EmitDelay")

					if emitDelay then
						TimescaleUtilities.Delay(emitDelay, function()
							descendant:Emit(descendant:GetAttribute("EmitCount"))
						end)
					else
						descendant:Emit(descendant:GetAttribute("EmitCount"))
					end
				end
			end
		end,
		AddBeam = function(instance)
			local attachment = Instance.new("Attachment")
			attachment.Parent = instance.PrimaryPart
			attachment.WorldCFrame = self.Model.Hand.CFrame

			TweenService:Create(attachment, TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				WorldCFrame = instance.PrimaryPart.CFrame
			}):Play()

			for _, child in self.Model.Hand.Beam:GetChildren() do
				local clone = child:Clone()
				clone.Parent = self.Model.Hand
				clone.Attachment0 = self.Model.Hand.Activate
				clone.Attachment1 = attachment
				clone.Enabled = true
				clone.Parent = self.Model.Hand

				table.insert(self._beams, clone)
			end
		end,
		Animation = function(p)
			if self._animationFunctions[p] then
				self._animationFunctions[p]()
			else
				self._animations[p]:Play()
			end
		end
	}
end

return Animator