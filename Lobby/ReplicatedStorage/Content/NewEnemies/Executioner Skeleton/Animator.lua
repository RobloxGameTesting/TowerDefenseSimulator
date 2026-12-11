local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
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

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")

	self.currentStance = ""
	self.currentAnimation = nil
	self.animationStances = {}

	for _, child in pairs(self.Model:WaitForChild("Animations"):GetChildren()) do
		self.animationStances[child.Name] = Animation.new({
			Track = child,
			Target = animationController,
			IsPersistent = true
		})
	end

	self.currentAxe = nil
	self.serverAxeStarted = 0
	self.axeTravelTime = 0
	self.axeRange = 0
	self.isThrowing = false
	self.axeDir = CFrame.identity

	function self.CreateAxe()
		if self.currentAxe ~= nil then
			self.currentAxe:Destroy()
		end

		local clone = self.Model.Weapon:Clone()

		for _, weldConstraint in pairs(clone.PrimaryPart:GetChildren()) do
			if weldConstraint:IsA("WeldConstraint") and weldConstraint.Part0 == clone.PrimaryPart then
				weldConstraint:Destroy()
			end
		end

		clone.Parent = workspace.CurrentCamera
		clone:PivotTo(self.Model.Weapon.PrimaryPart.CFrame)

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

				local v3 = self.axeDir * CFrame.new(0, 0, -v2) * CFrame.Angles(0, v * 18.84955592153876, 1.5707963267948966)

				self.currentAxe:PivotTo(v3)
			else
				self.isThrowing = false

				if self.currentAxe ~= nil then
					self.currentAxe:Destroy()
					self.currentAxe = nil
				end
			end
		end
	end))

	self.Maid:Mark(function()
		if self.currentAxe ~= nil then
			self.currentAxe:Destroy()
			self.currentAxe = nil
		end
	end)

	function self.HideAxe(flag: boolean)
		for _, part in pairs(self.Model.Weapon:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Transparency = flag == true and 1 or 0
			end
		end
	end

	self.Executables = {
		Face = function(p)
			self:Face(p, TweenInfo.new(0.3))
		end,
		Throw = function(data)
			self:SetStanceAnimation("ThrowIntro", 1)
			self.animationStances.WalkAnimation:Stop()

			self.serverAxeStarted = data.ServerTime + data.ThrowDelay
			self.axeTravelTime = data.TravelTime
			self.axeRange = data.Range
			self.axeDir = CFrame.new(self.Model.Weapon.PrimaryPart.Position, data.End)

			self:Face(data.End, TweenInfo.new(0.3))

			self:Delay(data.ThrowDelay)

			if self:IsAlive() then
				self.currentAxe = self.CreateAxe()
				self.isThrowing = true
				self:SetStanceAnimation("ThrowLoop", 1)
				self.HideAxe(true)

				if self.Model:FindFirstChild("Head") then
					self.Model.Head.Throw:Play()
				end

				self:Delay(data.TravelTime)
				self.isThrowing = false
				self:SetStanceAnimation("ThrowOutro", 1)

				if self.Model.Name ~= "Default" then
					self.HideAxe(false)
				end
			end
		end,
		ShootState = function(p)
			if p == false then
				self.animationStances.WalkAnimation:Play()
			end
		end,
		Death = function(_)
			self.animationStances.WalkAnimation:Stop()

			self:StopAllAnimations()

			if self.Model.Animations:FindFirstChild("Death") then
				self:SetStanceAnimation("Death", 1)
			end

			self.Model.Head.Rattle:Play()
		end
	}

	self.animationStances.WalkAnimation:Play()
	self.animationStances.WalkAnimation:AdjustSpeed(2)
end

return Animator