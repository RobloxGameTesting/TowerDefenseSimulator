local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
require(ReplicatedStorage.Shared.Modules.Scheduler)

local LocalPlayer = Players.LocalPlayer
local character = nil
local v = {}

local Animated = {}
Animated.__index = Animated

local create = Create("Part", {
	Name = "Hitbox",
	Size = Vector3.new(50, 50, 50),
	Color = Color3.fromRGB(255, 89, 89),
	Material = Enum.Material.SmoothPlastic,
	Shape = Enum.PartType.Ball,
	CastShadow = false,
	CanCollide = false,
	Anchored = true,
	Transparency = 1
})

local function getConfig(instance)
	local head = instance:FindFirstChild("Head")
	local lowerTorso = instance:FindFirstChild("LowerTorso") or instance:FindFirstChild("Torso")
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")

	if not (head and lowerTorso and humanoidRootPart) then
		return
	end

	local config = instance:FindFirstChild("Config")
	local neck = config and config:FindFirstChild("Neck")
	local waist = config and config:FindFirstChild("Waist")

	if not (neck and waist) then
		return
	end

	local neck2 = neck.Value
	local waist2 = waist.Value

	if neck2 and not neck2:IsA("Motor6D") then
		neck2 = nil
	end

	if waist2 and not waist2:IsA("Motor6D") then
		waist2 = nil
	end

	if not (neck2 and waist2) then
		return nil
	end

	local neck3

	if neck2 ~= nil then
		neck3 = neck2.C0
	end

	local waist3

	if waist2 ~= nil then
		waist3 = waist2.C0
	end

	return {
		Head = head,
		Torso = lowerTorso,
		RootPart = humanoidRootPart,
		Joints = { Neck = neck2, Waist = waist2 },
		Origins = { Neck = neck3, Waist = waist3 }
	}
end

function Animated.new(model)
	local self = setmetatable({ _model = model, _config = {} }, Animated)

	self:init()

	return self
end

function Animated:init()
	local parent = self._model
	local character2 = parent:FindFirstChild("Character")

	if character2 and character2:IsA("Model") then
		parent = character2
	end

	local animation = parent:WaitForChild("Animation")
	local animator = parent:FindFirstChild("Humanoid") or parent:WaitForChild("AnimationController")
	local breakers = parent:FindFirstChild("Breakers")

	local children = breakers and breakers:GetChildren()
	local tracks = breakers and {} or nil

	local function playTrack()
		local track = animator:LoadAnimation(animation)
		track.Looped = true
		local animationSpeed = parent:GetAttribute("AnimationSpeed") or 1

		if not parent:GetAttribute("Disabled") then
			track:Play()
		end

		track:AdjustSpeed(animationSpeed)

		parent:GetAttributeChangedSignal("Disabled"):Connect(function()
			if parent:GetAttribute("Disabled") then
				track:Stop()
			else
				track:Play()
			end
		end)
	end

	parent.ChildAdded:Connect(function(child)
		if child.Name == "Humanoid" then
			animator = child
			playTrack()
		end
	end)

	if children then
		for _, animation2 in children do
			table.insert(tracks, (animator:LoadAnimation(animation2)))
		end

		self._thread = task.spawn(function()
			while task.wait(math.random(5, 10)) do
				if parent:GetAttribute("Disabled") then
					continue
				end

				local v2 = tracks[math.random(1, #tracks)]
				v2:Play()
				v2.Ended:Wait()
			end
		end)
	end

	playTrack()

	self._config = getConfig(parent)

	local clone = create:Clone()
	clone.CFrame = (parent:FindFirstChild("HumanoidRootPart") or parent:FindFirstChild("RootPart")).CFrame
	clone.Parent = parent
	self._hitBox = clone

	clone.Touched:Connect(function(otherPart)
		if not (otherPart.Name == "HumanoidRootPart" and otherPart.Parent == Players.LocalPlayer.Character) then
			return
		end

		v[self] = true
	end)

	clone.TouchEnded:Connect(function(otherPart)
		if not (otherPart.Name == "HumanoidRootPart" and otherPart.Parent == Players.LocalPlayer.Character) then
			return
		end

		v[self] = nil
	end)
end

function Animated:Destroy()
	if self._thread then
		pcall(task.cancel, self._thread)
	end

	if self._hitBox then
		self._hitBox:Destroy()
	end

	if self._model then
		v[self] = nil
	end
end

function Animated:Step(p, vector3: Vector3)
	local config = self._config

	if not (config or self._model:GetAttribute("Disabled")) then
		return
	end

	local joints = config.Joints
	local origins = config.Origins

	local magnitude = (p.Position - config.RootPart.Position).Magnitude

	if magnitude > 30 then
		return
	end

	if magnitude > 15 then
		if joints.Neck then
			joints.Neck.C0 = joints.Neck.C0:lerp(origins.Neck, 0.1)
		end

		if joints.Waist then
			joints.Waist.C0 = joints.Waist.C0:lerp(origins.Waist, 0.1)
		end
	else
		local lookVector = config.Torso.CFrame.LookVector
		local magnitude2 = (config.Head.Position - vector3).Magnitude
		local v2 = config.Head.CFrame.Y - vector3.Y

		if joints.Neck then
			joints.Neck.C0 = joints.Neck.C0:lerp(
				origins.Neck * CFrame.Angles(
					-(math.atan(v2 / magnitude2) * 0.5),
					(config.Head.Position - vector3).Unit:Cross(lookVector).Y * 1,
					0
				),
				0.1
			)
		end

		if joints.Waist then
			joints.Waist.C0 = joints.Waist.C0:lerp(
				origins.Waist * CFrame.Angles(
					-(math.atan(v2 / magnitude2) * 0.5),
					(config.Head.Position - vector3).Unit:Cross(lookVector).Y * 0.5,
					0
				),
				0.1
			)
		end
	end
end

RunService.Stepped:Connect(function()
	local v2 = character
	character = LocalPlayer.Character

	if not character then
		return
	end

	if v2 ~= character then
		v = {}
	end

	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	local head = character:FindFirstChild("Head")

	if not (humanoidRootPart and head) then
		return
	end

	local position = head.Position

	for k in v do
		k:Step(humanoidRootPart, position)
	end
end)

return Animated