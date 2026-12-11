local Animator = {}
Animator.__index = Animator

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local mob = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Mob")

function Animator:Initialize()
	self.Executables = {
		Throw = function(position, p, duration)
			Animation.new({
				Track = self.Model.Animations.Cast,
				Target = self.Model.AnimationController
			}):Play()

			self:Delay(0.18)

			local clone = mob:WaitForChild("Spell"):Clone()
			clone.CFrame = CFrame.new(self.Model["Right Hand"].Position, position)
			clone.Parent = workspace.CurrentCamera

			local v = clone.CFrame - clone.Position

			local cast_SFX = self.Model.Head.Cast:Clone()
			cast_SFX.PlaybackSpeed = Random.new():NextInteger(1, 1.3)
			cast_SFX.Name = "Cast_SFX"
			cast_SFX.Parent = self.Model.Head
			cast_SFX:Play()

			TimescaleUtilities.Delay(cast_SFX.TimeLength, function()
				cast_SFX:Destroy()
			end)

			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
				{
					CFrame = CFrame.new(position) * v
				}
			):Play()

			TimescaleUtilities.Delay(duration, function()
				clone:Destroy()

				local clone2 = mob:WaitForChild("MagicExplosion"):Clone()
				clone2.Size = Vector3.new(0, 0, 0)
				clone2.CFrame = CFrame.new(position)
				clone2.Parent = workspace.CurrentCamera

				clone2.Aura.Enabled = true
				clone2.Center.Debris:Emit(20)
				clone2.Center.Impact:Emit(1)

				clone2.Sound.PlayOnRemove = true
				clone2.Sound:Destroy()

				TweenService:Create(
					clone2,
					TweenInfo.new(0.6, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0),
					{
						Size = Vector3.new(p * 2, p * 2, p * 2)
					}
				):Play()

				TweenService:Create(
					clone2,
					TweenInfo.new(1, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, 0),
					{ Transparency = 1 }
				):Play()

				TimescaleUtilities.Delay(2, function()
					clone2:Destroy()
				end)

				self:Delay(0.5)
				clone2.Aura.Enabled = false
			end)
		end,
		Summon = function(items)
			Animation.new({
				Track = self.Model.Animations.Summon,
				Target = self.Model.AnimationController
			}):Play()

			self.Model.Head.Summon:Play()

			for _, item in pairs(items) do
				local humanoidRootPart = self.Model:FindFirstChild("HumanoidRootPart")

				if not humanoidRootPart then
					continue
				end

				local effect = humanoidRootPart:FindFirstChild("SpawnFX"):Clone()
				effect.Name = "Effect"
				effect.Parent = workspace.Terrain
				effect.WorldPosition = item
				effect.Emitter.Enabled = true

				TimescaleUtilities.Delay(2, function()
					effect.Emitter.Enabled = false
				end)

				TimescaleUtilities.Delay(8, function()
					effect:Destroy()
				end)
			end
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Dead:Play()
		end
	}
end

return Animator