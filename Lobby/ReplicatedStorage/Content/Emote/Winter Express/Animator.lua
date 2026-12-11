local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Exponential)
local v = {
	equip = "rbxassetid://139117098711498",
	loop = { "rbxassetid://113230335163046", "rbxassetid://118305290649629" },
	idle = "rbxassetid://100442759975025"
}

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local instance = self.Character.Instance
	self._humanoid = instance:WaitForChild("Humanoid")
	self._root = instance:WaitForChild("HumanoidRootPart")

	self._hornElapsed = 0
	self._nextTrainHorn = 0

	self._train = instance:WaitForChild("Winter Train")
	self._wheels = self._train:WaitForChild("Wheels")
	self._body = self._train:WaitForChild("TrainBody")
	self._funnel = self._train:WaitForChild("Funneltop1")

	self:ToggleVFX(false)

	self:OnTrackPlayed(v.equip, function(equipTrack)
		self._equipTrack = equipTrack
		task.wait(1.98)
		equipTrack:AdjustSpeed(0)
		self:PlayTrack(v.idle, 0)
	end)

	self:PreloadTrack(v.idle)
	self:PreloadTrack(v.loop[1])
	self:PreloadTrack(v.loop[2])

	self:OnTrackPlayed(v.idle, function(loopTrack)
		self._loopTrack = loopTrack

		if self._equipTrack then
			self._equipTrack:Stop()
			self._equipTrack = nil
		end

		if self.Local and not self.Preview then
			task.defer(function()
				self._root.Anchored = false
			end)
		end
	end)

	if self.Preview then
		return
	end

	if self.Local then
		self._root.Anchored = true
		self.Maid:Mark(function()
			self._root.Anchored = false
		end)
	end

	self.Maid:Mark(RunService.Heartbeat:Connect(function(dt)
		self:Step(dt)
	end))
end

function Animator:IsMoving(): boolean
	return self._humanoid.MoveDirection.Magnitude > 0
end

function Animator:ToggleVFX(enabled: boolean)
	for _, effect in self._train:GetDescendants() do
		if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
			effect.Enabled = enabled
		end
	end
end

function Animator:Step(p: number)
	if not self._loopTrack then
		return
	end

	if self:IsMoving() then
		self._hornElapsed += p

		if not self._walkTrack then
			local serverTimeNow = math.floor((workspace:GetServerTimeNow()))
			self._walkTrack = self:PlayTrack(v.loop[Random.new(serverTimeNow):NextInteger(1, #v.loop)])
			self._loopTrack:Stop()

			self._hornElapsed = 0
			self._nextTrainHorn = Random.new():NextNumber(3, 6)

			self:ToggleVFX(true)

			if self._thread then
				task.cancel(self._thread)
				self._thread = nil
			end

			self._body.Chug:Play()
			TweenService:Create(self._body.Chug, tweenInfo, { Volume = 0.5 }):Play()
		end

		for _, child in self._wheels:GetChildren() do
			local motor6D = child:FindFirstChildWhichIsA("Motor6D")
			motor6D.C1 *= CFrame.Angles(p * 5, 0, 0)
		end

		if self._hornElapsed >= self._nextTrainHorn then
			self._hornElapsed = 0
			self._nextTrainHorn = Random.new():NextNumber(3, 6)
			self._body.ChooChoo:Play()
		end
	elseif self._walkTrack then
		self._loopTrack = self:PlayTrack(v.idle)

		self._walkTrack:Stop()
		self._walkTrack = nil

		self:ToggleVFX(false)

		TweenService:Create(self._body.Chug, tweenInfo, { Volume = 0 }):Play()

		if self._thread then
			task.cancel(self._thread)
		end

		self._thread = task.delay(tweenInfo.Time, function()
			self._body.Chug:Stop()
			self._thread = nil
		end)
	end
end

function Animator:Destroy()
	if self._walkTrack then
		self._walkTrack:Stop()
	end
end

return Animator