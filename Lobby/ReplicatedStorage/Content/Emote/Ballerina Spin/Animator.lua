local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local _ = {
	intro = "rbxassetid://130416071871843",
	loop = "rbxassetid://103312494708816",
	outro = "rbxassetid://131923274061403"
}

local _ = { intro = 89228071969087, loop = 118180587548358, outro = 74521684799622 }

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local humanoidRootPart = self.Character.Instance:WaitForChild("HumanoidRootPart")

	local animations = {
		loop = self:LoadAnimation("rbxassetid://103312494708816"),
		outro = self:LoadAnimation("rbxassetid://131923274061403", true)
	}

	local sounds = {
		intro = EasySound.Create({
			id = 89228071969087,
			parent = humanoidRootPart,
			volume = 1,
			audioGroup = "Emotes",
			timeScaled = false
		}),
		loop = EasySound.Create({
			id = 118180587548358,
			parent = humanoidRootPart,
			volume = 1,
			audioGroup = "Emotes",
			timeScaled = false,
			looped = true
		}),
		outro = EasySound.Create({
			id = 74521684799622,
			parent = humanoidRootPart,
			volume = 1,
			audioGroup = "Emotes",
			timeScaled = false
		})
	}

	self._animations = animations
	self._sounds = sounds
	self.Maid:Mark(sounds.intro)
	self.Maid:Mark(sounds.loop)
	self.OutroMaid:Mark(sounds.outro)

	ContentProvider:PreloadAsync({ sounds.intro, sounds.loop, sounds.outro })

	if not self:IsPlaying() then
		return
	end

	self._initialized = true

	self:OnTrackPlayed("rbxassetid://130416071871843", function(object)
		sounds.intro:Play()

		self:Delay(1.5, function()
			sounds.loop.Volume = 0
			sounds.loop.TimePosition = 0.1

			local tween = TweenService:Create(sounds.loop, TweenInfo.new(1, Enum.EasingStyle.Exponential), {
				Volume = 1
			})

			self.Maid:Mark(tween)
			tween:Play()

			sounds.loop:Play()
		end)

		task.wait(0.8)
		object:Stop()
		animations.loop:Play()
	end)
end

function Animator:Destroy()
	if not self._initialized or self.Preview then
		self.OutroMaid:Sweep()
		return
	end

	self._animations.outro:Play(0)
	self._sounds.outro:Play()
	self:FinishAfter(1.5)
end

return Animator