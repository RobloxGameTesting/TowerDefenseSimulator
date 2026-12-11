local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local Animator = {}

Animator.__index = Animator

function Animator:Initialize()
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

	local v = self.Replicator:Get("Health")
	local thread = nil

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Health"):Connect(function(p)
		if v < p then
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

		v = p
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