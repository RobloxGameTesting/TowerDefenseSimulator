local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local function scaleAnimationToTime(object, recoveryTime: number, value: number?)
	local v = tick() + (value or 1)
	local controller = object.Controller

	while controller.Length == 0 do
		if v < tick() then
			return
		end

		task.wait()
	end

	object:AdjustSpeed(controller.Length / recoveryTime)
end

local function createBall() -- 2 equivalent calls inferred from this helper
	local part = Instance.new("Part")
	part.Size = Vector3.new(1, 1, 1)
	part.Shape = Enum.PartType.Ball
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CastShadow = false

	return part
end

local function createShockwave(position: Vector3, explosionRadius: number, duration: number)
	local shockwave = Instance.new("Model")
	shockwave.Name = "Shockwave"
	shockwave.Parent = workspace.CurrentCamera
	local ball = createBall() -- inferred equivalent call
	ball.Size = Vector3.new(0.1, 0.1, 0.1)
	ball.Material = Enum.Material.Glass
	ball.Transparency = 1
	ball.Position = position
	ball.Color = Color3.new(1, 1, 1)
	ball.Parent = shockwave

	local highlight = Instance.new("Highlight")
	highlight.Enabled = false
	highlight.Parent = ball
	local ball2 = createBall() -- inferred equivalent call
	ball2.Size = Vector3.new(0.1, 0.1, 0.1)
	ball2.Material = Enum.Material.ForceField
	ball2.Color = Color3.new(1, 1, 1)
	ball2.Transparency = 0.5
	ball2.Position = position
	ball2.Parent = shockwave

	local tweenInfo = TweenInfo.new(duration)
	TweenService:Create(ball2, tweenInfo, {
		Size = Vector3.new(1, 1, 1) * (explosionRadius * 2)
	}):Play()

	local tween = TweenService:Create(ball, tweenInfo, {
		Size = Vector3.new(1, 1, 1) * (explosionRadius * 2),
		Transparency = 2
	})

	tween:Play()
	tween.Completed:Once(function()
		shockwave:Destroy()
	end)
end

function Animator:Initialize()
	local primaryPart = self.Model.PrimaryPart

	local animationController = self.Model:WaitForChild("AnimationController")

	local v = {}

	for _, animation in self.Model:WaitForChild("Animations"):GetChildren() do
		if not animation:IsA("Animation") then
			continue
		end

		local v2 = Animation.new({
			Track = animation,
			Target = animationController,
			IgnorePriority = true
		})

		v[animation.Name] = v2
	end

	local function hideShield() -- 2 equivalent calls inferred from this helper
		self.Model.Shield.Transparency = 1
	end

	if self.Replicator:Get("Shield") == 0 then
		hideShield() -- inferred equivalent call
	end

	self.Executables = {
		Death = function()
			v.Death:Play()
		end,
		ShieldBreak = function()
			local recoveryTime = self.Stats.RecoveryTime

			local v2 = v.Break
			local v3 = v2:Play()

			primaryPart.Sound:Play()

			v3:GetMarkerReachedSignal("CloneShield"):Once(function()
				local transformedWorldCFrame = self.PrimaryPart["Lower Torso"]["Upper Torso"]["Left Upper Arm"]["Left Lower Arm"].Shield.TransformedWorldCFrame

				local clone = self.Model.Shield:Clone()
				clone:ClearAllChildren()
				clone.Anchored = true
				clone.CFrame = transformedWorldCFrame
				clone.Transparency = 0
				clone.Parent = workspace.CurrentCamera

				local tween = TweenService:Create(clone, TweenInfo.new(3), { Transparency = 1 })

				tween:Play()
				tween.Completed:Once(function()
					clone:Destroy()
				end)
				hideShield() -- inferred equivalent call
			end)

			scaleAnimationToTime(v2, recoveryTime)

			Shaker:Shake({ 7, 30, 0, 2 }, 0, 2, { position = primaryPart.Position, radius = 100 })
			local v4 = 0.05

			for _ = 1, 5 do
				createShockwave(primaryPart.Position, self.Stats.ExplosionRadius, v4)
				task.wait(v4)
				v4 *= 1.5
			end
		end
	}
end

return Animator