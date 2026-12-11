local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local humanoidRootPart = self.Model:WaitForChild("HumanoidRootPart").HumanoidRootPart

	local track = self.Model:WaitForChild("AnimationController"):LoadAnimation(self.Model:WaitForChild("Animations"):WaitForChild("Idle"))
	self:UpdateWalkAnim()
	track:Play()

	local v = {
		humanoidRootPart:WaitForChild("Spear_top_l"),
		humanoidRootPart:WaitForChild("Spear_bot_l"),
		humanoidRootPart:WaitForChild("Spear_top_r"),
		humanoidRootPart:WaitForChild("Spear_bot_r")
	}

	function self.IgnoreList()
		local characters = {
			workspace.Towers,
			workspace.Enemies,
			workspace.Units,
			workspace.Map.Boundaries,
			workspace.Map.Environment
		}

		for _, child in pairs(game.Players:GetChildren()) do
			table.insert(characters, child.Character)
		end

		return characters
	end

	function self.Spike(position, p)
		local clone = ReplicatedStorage.Assets.Effects.Mob.VoidSpike:Clone()

		clone.Color = Color3.fromRGB(93, 226, 177)
		clone.CFrame = CFrame.new(position)
		clone.Transparency = 1
		clone.Size = Vector3.new(0, 0, 0)

		local vector3 = Vector3.new(p, p * 2, p)

		clone.Parent = workspace.Trash
		TweenService:Create(clone, TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
			Size = vector3,
			Transparency = 0,
			CFrame = CFrame.new(position)
		}):Play()
		TweenService:Create(clone, TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
			Size = vector3,
			Transparency = 0,
			CFrame = CFrame.new(position)
		}):Play()
		clone.Exp:Play()

		TimescaleUtilities.Delay(0.2, function()
			TweenService:Create(
				clone,
				TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{
					Transparency = 1,
					CFrame = CFrame.new(position),
					Size = Vector3.new(p / 2, p / 4, p / 2)
				}
			):Play()
			TimescaleUtilities.Delay(0.4, function()
				clone:Destroy()
			end)
		end)
	end

	self.Executables = {
		Throw = function(p, position, duration, p2)
			local clone = self.Model:WaitForChild("Trident"):Clone()
			local v2 = v[p].TransformedWorldCFrame * CFrame.Angles(-1.5707963267948966, 0, 0)

			clone.Glow.Transparency = 0
			clone.Handle.Transparency = 0
			clone.Handle.Anchored = true
			clone.Handle.Weld:Destroy()
			clone:SetPrimaryPartCFrame(CFrame.new(v2.p, position))
			clone.Parent = workspace.CurrentCamera

			local v3 = CFrame.new(v2.p, position) - v2.p

			TweenService:Create(
				clone.PrimaryPart,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{
					CFrame = CFrame.new(position) * v3
				}
			):Play()

			TimescaleUtilities.Delay(duration + 2, function()
				clone:Destroy()
			end)

			local ignoreList = self.IgnoreList()
			local ray = Ray.new(position + Vector3.new(0, 1, 0), Vector3.new(0, -100, 0))
			local part, v4 = workspace:FindPartOnRayWithIgnoreList(ray, ignoreList)

			if part then
				self:Delay(duration)
				self.Spike(v4, p2)
			end
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Died:Play()
		end
	}
end

return Animator