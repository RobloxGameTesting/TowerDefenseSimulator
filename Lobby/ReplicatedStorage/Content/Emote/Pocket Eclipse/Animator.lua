local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local _ = {
	intro = "rbxassetid://81155713399011",
	loop = "rbxassetid://73637472264879",
	outro = "rbxassetid://90991218299711"
}

local _ = { intro = 110997088590590, loop = 75327556252278, outro = 120013341505909 }

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local instance = self.Character.Instance
	self:OnTrackPlayed("rbxassetid://81155713399011", function(object)
		if self._sounds then
			self._sounds.intro:Play()
		end

		self:Delay(3.1, function()
			if object.IsPlaying then
				object:Stop()
			end

			self._loop = self:PlayTrack("rbxassetid://73637472264879")

			if self._loop then
				self._loop.Looped = true
			end

			if self._sounds then
				self._sounds.intro:Stop()
				self._sounds.loop:Play()
			end
		end)
	end)

	local preloadTrack = self:PreloadTrack("rbxassetid://73637472264879")
	preloadTrack.Looped = true
	self._outro = self:PreloadTrack("rbxassetid://90991218299711")

	local rightHand = instance:WaitForChild("RightHand")
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")

	if not self.Preview then
		local sounds = {
			intro = EasySound.Create({
				id = 110997088590590,
				parent = humanoidRootPart,
				audioGroup = "Emotes",
				timeScaled = false
			}),
			loop = EasySound.Create({
				id = 75327556252278,
				parent = humanoidRootPart,
				audioGroup = "Emotes",
				timeScaled = false,
				looped = true
			}),
			outro = EasySound.Create({
				id = 120013341505909,
				parent = humanoidRootPart,
				audioGroup = "Emotes",
				timeScaled = false
			})
		}

		self._sounds = sounds
		self.Maid:Mark(sounds.intro)
		self.Maid:Mark(sounds.loop)
		self.OutroMaid:Mark(sounds.outro)
	end

	local pocketEclipseVFX = instance:FindFirstChild("PocketEclipseVFX")

	if not (pocketEclipseVFX and pocketEclipseVFX:IsA("Model")) then
		return
	end

	local folder = nil

	for _, accessory in self.Replicator.Accessories do
		if accessory.Name == pocketEclipseVFX.Name then
			folder = accessory
			break
		end
	end

	if not folder then
		return
	end

	local humanoidRootPart2 = folder:FindFirstChild("HumanoidRootPart")
	local humanoidRootPart3 = pocketEclipseVFX:FindFirstChild("HumanoidRootPart")
	local handle = pocketEclipseVFX:FindFirstChild("Handle")

	if not (humanoidRootPart2 and humanoidRootPart2:IsA("BasePart") and humanoidRootPart3 and humanoidRootPart3:IsA("BasePart")) then
		return
	end

	if not (handle and handle:IsA("BasePart")) then
		return
	end

	pocketEclipseVFX.PrimaryPart = humanoidRootPart3
	local parts = {}

	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") then
			table.insert(parts, part)
		end
	end

	local count = 0
	local v = {}

	for _, part in pocketEclipseVFX:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		count += 1
		local v2 = parts[count]

		if not v2 then
			return
		end

		table.insert(v, {
			part = part,
			offset = humanoidRootPart2.CFrame:ToObjectSpace(v2.CFrame)
		})
	end

	for _, v2 in v do
		local part = v2.part

		part.Anchored = false
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Massless = true
	end

	local blackHole = pocketEclipseVFX:FindFirstChild("Black Hole", true)

	if blackHole and blackHole:IsA("BasePart") then
		for _, part in pocketEclipseVFX:GetDescendants() do
			if not (part:IsA("BasePart") and part.Parent:IsA("Model") and part.Parent.Name == "Rock") then
				continue
			end

			local weldConstraint = Instance.new("WeldConstraint")
			weldConstraint.Part0 = blackHole
			weldConstraint.Part1 = part
			weldConstraint.Parent = blackHole
		end
	end

	local handle2 = Instance.new("Motor6D")
	handle2.Name = "Handle"
	handle2.Part0 = rightHand
	handle2.Part1 = handle
	handle2.C0 = CFrame.new(
		0.0296275616,
		-0.370490074,
		-0.309261322,
		1,
		1.18381694e-41,
		0,
		1.18381694e-41,
		1,
		3.58732407e-43,
		0,
		3.58732407e-43,
		1
	)

	handle2.C1 = CFrame.new()
	handle2.Parent = rightHand
	self.Maid:Mark(handle2)

	EmitterManager.toggle(pocketEclipseVFX, true)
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

		self._outro:Play(0, 1, 3)

		if self._sounds then
			self._sounds.outro:Play()
		end

		self:FinishAfter(self._outro.Length / 3)
	end
end

return Animator