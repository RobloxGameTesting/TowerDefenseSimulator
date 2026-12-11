local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)

local random = Random.new()

local Animator = {}
Animator.__index = Animator

local snowballElf = ReplicatedStorage.Assets.Effects.Mob["Snowball Elf"]

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")

	local animationController = self.Model:WaitForChild("AnimationController")

	local v = Animation.new({
		Track = animations.Walk,
		Speed = animations.Walk:GetAttribute("Speed"),
		Target = animationController,
		IsPersistent = true,
		Properties = { Priority = Enum.AnimationPriority.Core }
	})

	local v2 = Animation.new({
		Track = animations.AimIdle,
		Target = animationController,
		IsPersistent = true,
		Properties = { Priority = Enum.AnimationPriority.Idle }
	})

	local v3 = Animation.new({
		Track = animations.Fire,
		Target = animationController,
		Preload = true,
		Properties = { Priority = Enum.AnimationPriority.Action }
	})

	self.snowballModel = snowballElf.Snowball
	local child = self.FBXModel and snowballElf:FindFirstChild(self.Model.Name)

	if child then
		self.snowballModel = child
	end

	function self.DoWalk()
		v:Play()
	end

	self.DoWalk()

	self.Executables = {
		Death = function(_)
			Animation.new({
				Track = animations.Death,
				Target = animationController,
				Properties = { Priority = Enum.AnimationPriority.Action4, Looped = false }
			}):Play()

			local handle = self.Model:FindFirstChild("Handle")

			if handle then
				handle.Transparency = 1
			end
		end,
		ShootState = function(p)
			if p then
				v:Stop()
				v2:Play()
			else
				self.DoWalk()
				v2:Stop()
			end
		end,
		Projectile = function(p)
			local handle = self.Model:WaitForChild("Handle")
			local vfx = self.Model:FindFirstChild("VFX")
			v3:Play()
			p.Part = self.snowballModel
			p.Turn = 180

			local attachment = nil

			if self.FBXModel then
				local configuration = handle:FindFirstChild("Configuration")
				local attachments = configuration and configuration:FindFirstChild("Attachments")
				local start = attachments and attachments:FindFirstChild("Start")

				if start then
					attachment = start.Value
				end
			else
				attachment = handle:FindFirstChild("Start") or vfx and vfx:FindFirstChild("Start")
			end

			if attachment and not attachment:IsA("Attachment") then
				attachment = attachment:FindFirstChild("Start")
			end

			p.Start = attachment and attachment.WorldCFrame or handle.CFrame

			if attachment then
				EmitterManager.manualEmit(attachment)
			end

			local fire = handle:FindFirstChild("Fire")

			if fire and fire:IsA("Sound") then
				local number = random:NextNumber(0.9, 1.2)
				local id = fire.SoundId

				if not string.find(id, "rbxassetid://") and string.find(id, "http://www.roblox.com/asset/") then
					local v4 = string.split(id, "=")
					local v5 = v4[2] and tonumber(v4[2])

					if v5 then
						id = "rbxassetid://" .. v5
					end
				end

				EasySound.Play({
					id = id,
					parent = handle,
					volume = fire.Volume,
					playbackSpeed = number,
					destroyOnEnd = true,
					audioGroup = "Towers"
				})
			end

			local v4 = Projectile:Throw(p, function(model)
				local v4

				if model:IsA("Model") then
					v4 = model.PrimaryPart
				end

				local humanoidRootPart = model:FindFirstChild("HumanoidRootPart")
					or v4
					or model:FindFirstChildWhichIsA("BasePart", true)

				if humanoidRootPart then
					EmitterManager.Emit("SnowExplosionSmall", CFrame.new(humanoidRootPart.Position))
				end
			end)

			if v4:FindFirstChild("GlowTrail") then
				v4.GlowTrail.Enabled = true
			end

			if v4:FindFirstChild("SharpTrail") then
				v4.SharpTrail.Enabled = true
			end
		end,
		Face = function(p)
			self:Face(p, TweenInfo.new(0.3))
		end
	}
end

return Animator