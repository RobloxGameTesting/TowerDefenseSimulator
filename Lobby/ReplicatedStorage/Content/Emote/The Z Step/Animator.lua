local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local v = { 25954372, 25954392, 25954407 }

local random = Random.new()
local numberRange = NumberRange.new(1, 4)

local function getSound(p: number?)
	local sound

	repeat
		sound = v[random:NextInteger(1, #v)]
	until sound ~= p or #v < 2

	return sound
end

local Animator = {}

function Animator:Initialize()
	local character = self.Character

	local root = character.Root
	local humanoid = character.Humanoid

	local v2 = nil
	local v3 = tick() + random:NextInteger(numberRange.Min, numberRange.Max)

	if self.Preview then
		return
	end

	self.walkToPoint = RunService.Heartbeat:Connect(function()
		if self.Local then
			humanoid:MoveTo(root.Position + root.CFrame.LookVector * 10)
		end

		if v3 < tick() then
			v2 = getSound(v2)
			local create = Create("Sound", {
				Name = "ZombieSound",
				Volume = 1,
				Looped = false,
				SoundId = `rbxassetid://{v2}`,
				SoundGroup = SoundService.Emotes,
				Pitch = random:NextNumber(0.9, 1.2),
				Parent = root
			})

			create.Ended:Connect(function()
				create:Destroy()
			end)

			v3 = tick() + create.TimeLength + random:NextInteger(numberRange.Min, numberRange.Max)
			create:Play()
		end
	end)
end

function Animator:Destroy()
	if self.Local then
		self.Character.Humanoid:MoveTo(self.Character.Root.Position)
	end

	if self.walkToPoint then
		self.walkToPoint:Disconnect()
		self.walkToPoint = nil
	end
end

return Animator