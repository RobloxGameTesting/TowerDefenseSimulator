local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local _ = {
	intro = "rbxassetid://99131414572593",
	idle = "rbxassetid://111268637496956",
	flip = "rbxassetid://132855440430308"
}

local _ = { loop = 105666534580655, flip = 102346733773696 }

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")

	local grilling = instance:WaitForChild("Grilling")
	local patty = grilling:WaitForChild("Patty")
	local spatula = grilling:WaitForChild("Spatula")
	local rightHand = instance:WaitForChild("RightHand")
	local grill_base = grilling:WaitForChild("Grill"):WaitForChild("grill_base")
	local pattyMotor = grilling:WaitForChild("PattyMotor")
	local spatulaMotor = grilling:WaitForChild("SpatulaMotor")
	local grillMotor = grilling:WaitForChild("GrillMotor")
	pattyMotor.Part0 = humanoidRootPart
	pattyMotor.Part1 = patty
	spatulaMotor.Part0 = rightHand
	spatulaMotor.Part1 = spatula
	grillMotor.Part0 = humanoidRootPart
	grillMotor.Part1 = grill_base

	if self.Preview then
		return
	end

	local function runFlipping() -- 1 equivalent call inferred from this helper
		if not self.thread then
			self.thread = task.spawn(function()
				task.wait(2.3)

				while true do
					self:PlayTrack("rbxassetid://111268637496956")
					task.wait(10)
					self._soundFlip = EasySound.Play({
						id = 102346733773696,
						destroyOnEnd = true,
						volume = 0.5,
						soundGroupName = "Emotes",
						position = humanoidRootPart.Position,
						timeScaled = false
					})

					self:PlayTrack("rbxassetid://132855440430308")
					task.wait(2.5)
				end
			end)
		end
	end

	self._soundLoop = EasySound.Play({
		id = 105666534580655,
		destroyOnEnd = true,
		looped = true,
		volume = 0.5,
		soundGroupName = "Emotes",
		position = humanoidRootPart.Position,
		timeScaled = false
	})

	self._soundFlip = EasySound.Play({
		id = 102346733773696,
		destroyOnEnd = true,
		volume = 0.5,
		soundGroupName = "Emotes",
		position = humanoidRootPart.Position,
		timeScaled = false
	})

	self:PreloadTrack("rbxassetid://111268637496956")
	self:PreloadTrack("rbxassetid://132855440430308")
	self:OnTrackPlayed("rbxassetid://99131414572593", function(object)
		task.wait(2.3)
		object:Stop()
	end)
	runFlipping() -- inferred equivalent call
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	if self._soundLoop then
		self._soundLoop:Destroy()
	end

	if self._soundFlip then
		self._soundFlip:Destroy()
	end

	if self.thread then
		task.cancel(self.thread)
		self.thread = nil
	end
end

return Animator