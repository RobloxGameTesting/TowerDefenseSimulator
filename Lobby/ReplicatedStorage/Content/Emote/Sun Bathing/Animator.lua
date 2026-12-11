local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local _ = { intro = "rbxassetid://113441922159950", loop = "rbxassetid://136449912497444" }

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")

	local tanningChair = instance:WaitForChild("TanningChair")
	local loungechairMotor = tanningChair:WaitForChild("LoungechairMotor")
	local sheetMotor = tanningChair:WaitForChild("SheetMotor")
	local sheet_2 = tanningChair:WaitForChild("TanningSheet"):WaitForChild("Sheet_2")
	local loungechair = tanningChair:WaitForChild("loungechair")
	sheetMotor.Part0 = humanoidRootPart
	sheetMotor.Part1 = sheet_2
	loungechairMotor.Part0 = humanoidRootPart
	loungechairMotor.Part1 = loungechair

	self._sound = EasySound.Play({
		id = 136853751931198,
		destroyOnEnd = true,
		volume = 0.5,
		soundGroupName = "Emotes",
		position = humanoidRootPart.Position,
		timeScaled = false
	})

	if self.Preview then
		local humanoid = instance:WaitForChild("Humanoid")
		humanoid.HipHeight = 2
		return
	end

	self:PreloadTrack("rbxassetid://136449912497444")
	self:OnTrackPlayed("rbxassetid://113441922159950", function(object)
		task.wait(1.5)
		object:Stop()
		self:PlayTrack("rbxassetid://136449912497444")
	end)
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	if self._sound then
		self._sound:Destroy()
	end
end

return Animator