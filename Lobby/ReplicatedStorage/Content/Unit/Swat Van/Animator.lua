local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Animator = {}
Animator.__index = Animator

local random = Random.new()

local function leftOrRight(): number -- 1 equivalent call inferred from this helper
	return if random:NextInteger(0, 1) == 1 then 1 else -1
end

function Animator.Face(p, p2)
	local lookVector = p.Model.Weapon.Turret.CFrame.lookVector
	local unit = (p2 - p.Model.Weapon.Turret.Position).Unit

	local v = math.deg(math.atan2(lookVector.Z, lookVector.X) - math.atan2(unit.Z, unit.X)) * 0.017453292519943295

	local c0 = p.Model.PrimaryPart:WaitForChild("Motor").C0

	p.Model.PrimaryPart.Motor.C0 = c0 * CFrame.Angles(0, v, 0)
end

function Animator:Initialize()
	local drive = self.Model.PrimaryPart:WaitForChild("Drive")
	self._driveLoop = EasySound.Create({
		id = drive.SoundId,
		parent = self.Model.PrimaryPart,
		volume = drive.Volume,
		looped = true,
		audioGroup = "Towers",
		playbackSpeed = drive.PlaybackSpeed or 1
	})

	self._driveLoop:Play()
	self.Replicator:Set("Name", "Swat Van")

	local health = self.Replicator:Get("Health")
	self.Replicator:GetStateChangedSignal("Health"):Connect(function()
		if self.Replicator:Get("Health") < health then
			local hit = self.Model.PrimaryPart:FindFirstChild("Hit")

			if hit and hit:IsA("Sound") then
				EasySound.Play({
					id = hit.SoundId,
					parent = self.Model.PrimaryPart,
					volume = hit.Volume,
					playbackSpeed = Random.new():NextNumber(0.88, 1),
					destroyOnEnd = true,
					audioGroup = "Towers"
				})
			end
		end
	end)

	self.Animations = {}

	for _, childName in { "Walk" } do
		local v = Animation.new({
			Track = self.Model.Animations:WaitForChild(childName),
			Target = self.Model:WaitForChild("AnimationController"):WaitForChild("Animator"),
			IgnorePriority = true
		})

		self.Animations[childName] = v
	end

	self.Animations.Walk:Play()

	self.Executables = {
		Death = function(p)
			self.Animations.Walk:Stop()

			local death = self.Model.PrimaryPart:FindFirstChild("Death")

			if death and death:IsA("Sound") then
				EasySound.Play({
					id = death.SoundId,
					parent = self.Model.PrimaryPart,
					volume = death.Volume,
					destroyOnEnd = true,
					audioGroup = "Towers"
				})
			end

			self.Dead = true

			local number = Random.new():NextNumber(-40, 40)
			local cframe = self.Model.PrimaryPart.CFrame * CFrame.new(leftOrRight() * 2.5, -0.5, 0) * CFrame.Angles(0, math.rad(number), 0) -- inferred equivalent call

			for _, descendant in pairs(self.Model:GetDescendants()) do
				if descendant:IsA("SpecialMesh") then
					descendant.TextureId = ""
				elseif descendant:IsA("SurfaceAppearance") then
					descendant:Destroy()
				elseif descendant:IsA("BasePart") then
					descendant.BrickColor = BrickColor.new("Black")
					descendant.Material = Enum.Material.CorrodedMetal

					if descendant:IsA("MeshPart") then
						descendant.TextureID = ""
					end
				end
			end

			EffectsController.Explosion({ Position = self.Model.Hitbox.Position, Radius = 3 })

			for _, child in ReplicatedStorage.Assets.Effects.Client.VehicleFlames:GetChildren() do
				local clone = child:Clone()
				clone.Parent = self.Model.Hitbox
			end

			if self._driveLoop then
				EasySound.Destroy(self._driveLoop)
				self._driveLoop = nil
			end

			local numberValue = Instance.new("NumberValue")
			numberValue.Value = 1

			spr.target(self.Model.PrimaryPart, 0.36, 2, { CFrame = cframe })
			spr.target(numberValue, 1, 3, { Value = 0.8 })

			local renderSteppedConnection = RunService.RenderStepped:Connect(function()
				self.Model:ScaleTo(numberValue.Value)
			end)

			self:Delay(p)
			spr.stop(numberValue)
			numberValue:Destroy()

			if self.Model and self.Model.Parent and self.Model.PrimaryPart then
				spr.stop(self.Model.PrimaryPart)
			end

			renderSteppedConnection:Disconnect()
		end
	}
end

return Animator