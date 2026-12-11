local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local y = self.Character.Instance:GetExtentsSize().Y

	self._effect = ReplicatedStorage.Assets.Emotes.Chilly.SnowVFX:Clone()
	self._effect.Parent = self.Character.Instance.HumanoidRootPart
	self._effect.CFrame = self.Character.Instance.HumanoidRootPart.CFrame * CFrame.new(0, y / 2 + 5, 0)

	local sound = Instance.new("Sound")
	sound.Looped = true
	sound.SoundId = "rbxassetid://106049033263306"
	sound.SoundGroup = SoundService:WaitForChild("Emotes")
	sound.Parent = self.Character.Instance.HumanoidRootPart
	sound:Play()

	self._sound = sound
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	self._effect:Destroy()
	self._sound:Destroy()
end

return Animator