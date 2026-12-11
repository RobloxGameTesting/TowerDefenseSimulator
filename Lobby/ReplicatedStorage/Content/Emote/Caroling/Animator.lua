local SoundService = game:GetService("SoundService")

local v = {
	"rbxassetid://133993011793206",
	"rbxassetid://114894303819142",
	"rbxassetid://91320787276057",
	"rbxassetid://75089039843770",
	"rbxassetid://77326999029441",
	"rbxassetid://105226887981421",
	"rbxassetid://116469571110049"
}

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	if self.Local then
		self:PlayTrack(v[math.random(1, #v)], 0)
	end

	local sound = Instance.new("Sound")
	sound.Looped = true
	sound.SoundId = "rbxassetid://76945970216621"
	sound.SoundGroup = SoundService.Emotes
	sound.Parent = self.Character.Instance.HumanoidRootPart
	sound:Play()

	self._sound = sound
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	self._sound:Destroy()
end

return Animator