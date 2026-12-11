local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local CurrentCamera = workspace.CurrentCamera

local Animator = {}
Animator.__index = Animator

local function createPaintBullet(vector3: Vector3, color: Color3)
	local clone = ReplicatedStorage.Assets.Effects.Projectile.PaintBullet:Clone()
	clone.Size = vector3
	clone.Color = color
	local position = Vector3.new(0, 1, 0) * (vector3.Y / 2 + 0.15)
	clone.Attachment.Top.Position = position
	clone.Attachment.Bottom.Position = -position

	for _, effect in clone:GetDescendants() do
		if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
			effect.Color = ColorSequence.new(color)
		end
	end

	return clone
end

local function adjustAnimationToLength(object, p: number, value: number?)
	local v = tick() + (value or 1)
	local controller = object.Controller

	while controller.Length == 0 do
		if v < tick() then
			return
		end

		task.wait()
	end

	object:AdjustSpeed(controller.Length / p)
end

function Animator:Initialize()
	local value = self.Model:WaitForChild("Start").Value

	local animationController = self.Model:WaitForChild("AnimationController")

	local v = {}

	for _, animation in self.Model:WaitForChild("Animations"):GetChildren() do
		if not animation:IsA("Animation") then
			continue
		end

		local v2 = Animation.new({
			Target = animationController,
			Track = animation,
			Preload = true,
			Entity = self
		})

		v[animation.Name] = v2
	end

	local face = self.Model:WaitForChild("Face")
	local function changeFace(face2: number)
		for _, decal in face:GetChildren() do
			if not decal:IsA("Decal") then
				continue
			end

			if decal.Name == `Face{face2}` then
				decal.Transparency = 0
			else
				decal.Transparency = 1
			end
		end
	end

	self.Replicator:GetStateChangedSignal("Face"):Connect(changeFace)
	changeFace(self.Replicator:Get("Face"))

	self.Executables = {
		Death = function()
			v.Death:Play()
		end,
		Projectile = function(cframe, duration)
			local paintSplatter = self.Stats.Abilities.PaintSplatter
			local attackTime = paintSplatter.AttackTime
			local v2 = attackTime * 0.6
			local hitscanRadius = paintSplatter.HitscanRadius

			self:Face(cframe, TweenInfo.new(v2 * 0.75))

			local attack = v.Attack

			if attack then
				attack:Play()
				adjustAnimationToLength(attack, attackTime)
			end

			TimescaleUtilities.Wait(v2)

			local vector3 = Vector3.new(hitscanRadius / 4, hitscanRadius / 4, hitscanRadius)
			local paintBullet = createPaintBullet(vector3, Color3.new(0, 0, 1))
			paintBullet.Parent = CurrentCamera
			paintBullet.CFrame = CFrame.lookAt(value.WorldPosition, cframe.Position)
			local tween = TweenService:Create(paintBullet, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
				CFrame = cframe
			})

			tween:Play()
			tween.Completed:Once(function()
				paintBullet.Transparency = 1
				EmitterManager.toggle(paintBullet, false, "ParticleEmitter")
				Debris:AddItem(paintBullet, 2)
			end)

			TimescaleUtilities.Wait(duration)

			local v3 = paintSplatter.SpreadRadius / paintSplatter.SpreadPower

			local v4 = {
				Color3.fromRGB(255, 0, 0),
				Color3.fromRGB(0, 255, 0),
				Color3.fromRGB(0, 255, 255),
				Color3.fromRGB(255, 255, 0)
			}
			local total = 0

			for i = 1, paintSplatter.SpreadCount do
				total += 360 / paintSplatter.SpreadCount

				local cframe2 = cframe * CFrame.Angles(0, math.rad(total), 0) * CFrame.new(0, 0, -paintSplatter.SpreadRadius)

				local paintBullet2 = createPaintBullet(vector3, v4[i % #v4 + 1])
				paintBullet2.CFrame = CFrame.lookAt(cframe.Position, cframe2.Position)
				local tween2 = TweenService:Create(paintBullet2, TweenInfo.new(v3, Enum.EasingStyle.Linear), {
					CFrame = cframe2
				})

				tween2:Play()
				tween2.Completed:Once(function()
					paintBullet2.Transparency = 1
					EmitterManager.toggle(paintBullet2, false, "ParticleEmitter")
					Debris:AddItem(paintBullet2, 2)
				end)
				paintBullet2.Parent = CurrentCamera
			end
		end,
		Summon = function()
			local summon = v.Summon

			if summon then
				summon:Play()
				adjustAnimationToLength(summon, self.Stats.Abilities.Summon.SummonTime)
			end
		end
	}
end

return Animator