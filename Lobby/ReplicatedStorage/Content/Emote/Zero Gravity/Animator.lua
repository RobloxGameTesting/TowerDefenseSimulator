local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local _ = {
	intro = "rbxassetid://105482444681224",
	loop = "rbxassetid://103922926015380",
	outro = "rbxassetid://85948679109767"
}

local _ = { intro = 99855263484711, loop = 134215664442152, outro = 84861027400929 }

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local instance = self.Character.Instance
	self._humanoid = instance:WaitForChild("Humanoid")
	self._root = instance:WaitForChild("HumanoidRootPart")

	self:PreloadTrack("rbxassetid://103922926015380")
	self._outro = self:PreloadTrack("rbxassetid://85948679109767")
	local sounds

	if self.Preview then
		sounds = nil
	else
		sounds = {
			intro = EasySound.Create({
				id = 99855263484711,
				parent = self._root,
				audioGroup = "Emotes",
				timeScaled = false
			}),
			loop = EasySound.Create({
				id = 134215664442152,
				parent = self._root,
				audioGroup = "Emotes",
				timeScaled = false,
				looped = true
			}),
			outro = EasySound.Create({
				id = 84861027400929,
				parent = self._root,
				audioGroup = "Emotes",
				timeScaled = false
			})
		}

		self._sounds = sounds
		self.Maid:Mark(sounds.intro)
		self.Maid:Mark(sounds.loop)
		self.OutroMaid:Mark(sounds.outro)
	end

	self:OnTrackPlayed("rbxassetid://105482444681224", function(object)
		if sounds then
			sounds.intro:Play()
			self.Maid:Mark(sounds.intro.Ended:Once(function()
				if self:IsPlaying() then
					sounds.loop:Play()
				end
			end))
		end

		task.wait(3.8)
		object:Stop()
		self._loop = self:PlayTrack("rbxassetid://103922926015380")

		if sounds and not sounds.loop.IsPlaying then
			sounds.loop:Play()
		end
	end)

	if self.Preview then
		return
	end

	local zeroGravityVFX = instance:FindFirstChild("ZeroGravityVFX") or instance:WaitForChild("ZeroGravityVFX")
	local primaryPart = zeroGravityVFX.PrimaryPart or zeroGravityVFX:WaitForChild("RootPart")

	local zeroGravityVFXAttachment = self._root:FindFirstChild("RootAttachment")

	if not (zeroGravityVFXAttachment and zeroGravityVFXAttachment:IsA("Attachment")) then
		zeroGravityVFXAttachment = Instance.new("Attachment")
		zeroGravityVFXAttachment.Name = "ZeroGravityVFXAttachment"
		zeroGravityVFXAttachment.Parent = self._root
		self.Maid:Mark(zeroGravityVFXAttachment)
	end

	zeroGravityVFX:PivotTo(self._root.CFrame)

	local zeroGravityVFXAttachment2 = Instance.new("Attachment")
	zeroGravityVFXAttachment2.Name = "ZeroGravityVFXAttachment"
	zeroGravityVFXAttachment2.CFrame = zeroGravityVFXAttachment.CFrame
	zeroGravityVFXAttachment2.Parent = primaryPart

	local rigidConstraint = primaryPart:FindFirstChildOfClass("RigidConstraint")

	if rigidConstraint then
		rigidConstraint.Attachment1 = zeroGravityVFXAttachment
	end

	EmitterManager.toggle(zeroGravityVFX, true)
end

function Animator:Destroy()
	if self._loop then
		self._loop:Stop()
	end

	if self._outro then
		local instance = self.Character.Instance
		local humanoid = instance:FindFirstChildOfClass("Humanoid")
		local walkSpeed = humanoid and humanoid.WalkSpeed
		local jumpPower = humanoid and humanoid.JumpPower
		local movementLocked = instance:GetAttribute("MovementLocked")

		if self.Local and humanoid then
			instance:SetAttribute("MovementLocked", true)
			humanoid.WalkSpeed = 0
			humanoid.JumpPower = 0
			self.OutroMaid:Mark(function()
				if instance.Parent then
					instance:SetAttribute("MovementLocked", movementLocked)
				end

				if humanoid.Parent then
					humanoid.WalkSpeed = walkSpeed
					humanoid.JumpPower = jumpPower
				end
			end)
		end

		self._outro:Play()

		if self._sounds then
			self._sounds.outro:Play()
		end

		self:FinishAfter(2.8)
	end
end

return Animator