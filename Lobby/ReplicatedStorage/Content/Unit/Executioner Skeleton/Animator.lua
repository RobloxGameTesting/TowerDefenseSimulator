local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local Animator = {}
Animator.__index = Animator

function Animator:SetStanceAnimation(currentStance, p)
	local animationStance = self.animationStances[currentStance]
	local timePosition = 0

	if animationStance then
		if self.currentAnimation == animationStance then
			return
		end

		animationStance:Play()

		if p then
			if animationStance.Looped then
				p = math.clamp(p - 0.1, 0, 1e999)
			end

			animationStance:AdjustSpeed(p)
		end
	end

	for k, animationStance2 in pairs(self.animationStances) do
		if animationStance2.IsPlaying and k == currentStance then
			local v = animationStance2.TimePosition / animationStance2.Length

			timePosition = animationStance.Length * v
		end

		if animationStance2 ~= animationStance then
			animationStance2:Stop()
		end
	end

	if animationStance then
		animationStance.TimePosition = timePosition
		self.currentAnimation = animationStance
	end

	self.currentStance = currentStance
end

function Animator:StopAllAnimations()
	for _, animationStance in pairs(self.animationStances) do
		animationStance:Stop()
	end
end

function Animator:FinishThrow()
	self.isThrowing = false

	if self.currentAxe ~= nil then
		self.currentAxe:Destroy()
		self.currentAxe = nil
	end

	if self.Model.Parent and self.Model:FindFirstChild("Weapon") then
		self.HideAxe(false)
	end
end

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")

	self.currentStance = ""
	self.currentAnimation = nil
	self.animationStances = {}

	for _, child in pairs(self.Model:WaitForChild("Animations"):GetChildren()) do
		self.animationStances[child.Name] = Animation.new({
			Track = child,
			Target = animationController,
			IsPersistent = true,
			Entity = self
		})
	end

	function self.DoWalk()
		self.animationStances.Walk:Play()
	end
	self.DoWalk()

	self.currentAxe = nil
	self.serverAxeStarted = 0
	self.axeTravelTime = 0
	self.axeRange = 0
	self.isThrowing = false
	self._axeDead = false
	self.axeDir = CFrame.identity

	function self.CreateAxe()
		if self.currentAxe ~= nil then
			self.currentAxe:Destroy()
		end

		local weapon = self.Model:FindFirstChild("Weapon")
		local handle = weapon and weapon:FindFirstChild("Handle")

		if not handle then
			return nil
		end

		local clone = weapon:Clone()

		for _, child in pairs(clone.Handle:GetChildren()) do
			if child:IsA("Motor6D") then
				child:Destroy()
			end

			if child:IsA("WeldConstraint") and child.Part0 == clone.Handle then
				child:Destroy()
			end
		end

		clone.Parent = workspace.CurrentCamera

		if clone.ClassName == "Folder" and clone:FindFirstChild("Handle") then
			clone.Handle.CFrame = handle.CFrame
		else
			clone:PivotTo(handle.CFrame)
		end

		for _, part in clone:GetChildren() do
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end

		return clone
	end

	function self.getAxePosition(p, p2, p3)
		return p2 * math.sin(3.141592653589793 / p3 * p)
	end

	self.Maid:Mark(RunService.RenderStepped:Connect(function(_)
		if self.currentAxe ~= nil and self.isThrowing then
			local v = (workspace:GetServerTimeNow() - self.serverAxeStarted) * GameState.TimeScale

			if v < self.axeTravelTime and self:IsAlive() and self.currentAxe ~= nil then
				local v2 = math.clamp(self.getAxePosition(v, self.axeRange, self.axeTravelTime), 0, 1e999)

				local cframe = self.axeDir * CFrame.new(0, 0, -v2) * CFrame.Angles(0, v * 18.84955592153876, 1.5707963267948966)

				if self.Model.Name == "Creepy Santa" then
					cframe *= CFrame.Angles(0, 3.141592653589793, 1.5707963267948966)
				end

				if self.currentAxe.ClassName == "Folder" and self.currentAxe:FindFirstChild("Handle") then
					self.currentAxe.Handle.CFrame = cframe
				elseif self.currentAxe.ClassName == "Model" then
					self.currentAxe:PivotTo(cframe)
				end
			else
				self:FinishThrow()
			end
		end
	end))

	self.Maid:Mark(function()
		self:FinishThrow()
	end)

	function self.HideAxe(flag: boolean)
		local weapon = self.Model:FindFirstChild("Weapon")

		if not weapon then
			return
		end

		for _, part in pairs(weapon:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Transparency = flag == true and 1 or 0
			end
		end
	end

	self.HideAxe(false)

	self.Executables = {
		Face = function(p)
			self:Face(p, TweenInfo.new(0.3))
		end,
		Throw = function(data)
			local weapon = self.Model:FindFirstChild("Weapon")
			local handle = weapon and weapon:FindFirstChild("Handle")

			if not handle then
				return
			end

			self:SetStanceAnimation("ThrowIntro", 1)

			self.serverAxeStarted = data.ServerTime + data.ThrowDelay
			self.axeTravelTime = data.TravelTime
			self.axeRange = data.Range
			self.axeDir = CFrame.new(handle.Position, data.End)

			self:Face(data.End, TweenInfo.new(0.3))

			self:Delay(data.ThrowDelay)

			if self:IsAlive() and not self._axeDead then
				self.currentAxe = self.CreateAxe()

				if not self.currentAxe then
					return
				end

				self.isThrowing = true
				self:SetStanceAnimation("ThrowLoop", 1)
				self.HideAxe(true)
				local throw = (self.Model:FindFirstChild("Head") or self.Model.PrimaryPart):FindFirstChild("Throw")

				if throw and throw:IsA("Sound") then
					EasySound.Play({
						id = throw.SoundId,
						parent = throw.Parent,
						volume = throw.Volume,
						destroyOnEnd = true,
						audioGroup = "Towers"
					})
				end

				self:Delay(data.TravelTime)
				self:FinishThrow()

				if self:IsAlive() and not self._axeDead then
					self:SetStanceAnimation("ThrowOutro", 1)
				end
			end
		end,
		ShootState = function(p)
			if p == false then
				self.DoWalk()
			end
		end,
		Death = function(_)
			self._axeDead = true
			self:FinishThrow()

			self:StopAllAnimations()

			if self.Model.Animations:FindFirstChild("Death") then
				self:SetStanceAnimation("Death", 1)
			end

			local rattle = (self.Model:FindFirstChild("Head") or self.Model.PrimaryPart):FindFirstChild("Rattle")

			if rattle and rattle:IsA("Sound") then
				EasySound.Play({
					id = rattle.SoundId,
					parent = rattle.Parent,
					volume = rattle.Volume,
					destroyOnEnd = true,
					audioGroup = "Towers"
				})
			end
		end
	}
end

return Animator