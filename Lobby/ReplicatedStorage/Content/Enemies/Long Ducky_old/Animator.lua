game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

function Animator:Initialize()
	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		humanoidRootPart.CFrame = CFrame.new(
			humanoidRootPart.CFrame.Position,
			(Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z))
		)
	end

	function self.Spike(p, p2, p3)
		local clone = ReplicatedStorage.Assets.Effects.Mob.VoidSpike:Clone()
		clone.Color = BrickColor.new("Brick yellow").Color

		clone.CFrame = CFrame.new(p + Vector3.new(0, p3, 0))
		local cframe = clone.CFrame

		clone.Size = Vector3.new(0, 0, 0)

		local vector3 = Vector3.new(p2, p2 / 4, p2)

		clone.Parent = workspace.Trash
		TweenService:Create(clone, TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
			Size = vector3
		}):Play()
		TweenService:Create(clone, TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
			CFrame = cframe
		}):Play()
		clone.Exp:Play()

		TimescaleUtilities.Delay(0.2, function()
			TweenService:Create(
				clone,
				TweenInfo.new(0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 1 }
			):Play()
			self:Delay(0.4)
			clone:Destroy()
		end)
	end

	self.Executables = {
		Face = function(p)
			self.Face(p)
		end,
		Slash = function(p, items, p2)
			Animation.new({
				Track = self.Model.Animations.Attack,
				Target = self.Model.AnimationController
			}):Play()

			self:Delay(0.26666666666)
			task.spawn(function()
				for _, item in pairs(items) do
					if item ~= nil then
						self.Spike(item, p, 0.5)
					end

					self:Delay(p2)
				end
			end)
			self:Delay(0.56666666666)
		end
	}
end

return Animator