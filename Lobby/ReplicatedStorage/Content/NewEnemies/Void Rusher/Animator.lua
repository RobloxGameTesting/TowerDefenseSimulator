local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local function isLowQuality(): boolean -- 1 equivalent call inferred from this helper
	local savedQualityLevel = SettingsController.User:Get("SavedQualityLevel")

	if not savedQualityLevel then
		return true
	end

	if savedQualityLevel ~= Enum.QualityLevel.Automatic.Value then
		return savedQualityLevel <= Enum.SavedQualitySetting.QualityLevel5.Value
	end

	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return true
	end

	return false
end

function Animator:_popShield()
	if not isLowQuality() then -- inferred equivalent call
		local clone = self.Model.ShieldMesh:Clone()

		for _, child in clone:GetChildren() do
			child:Destroy()
		end

		clone.Anchored = true
		clone.Transparency = 0
		clone.Parent = workspace.Trash
		local v = math.pow(-1, (math.random(0, 1))) * 2
		local v2 = math.pow(-1, (math.random(0, 1))) * 2
		local v3 = self.Model.HumanoidRootPart.CFrame * CFrame.new(v, -1, -self.Speed + v2)

		local v4 = {
			start = clone.Position,
			goal = v3.Position,
			dtMultiplier = 4,
			gravity = -1.5,
			velocity = 3.5
		}

		local rotation = clone.CFrame.Rotation

		local v5 = rotation * CFrame.Angles(math.rad(v * 60), 0, (math.rad(v2 * 60))) * CFrame.new(0, -2, 0)

		TimescaleUtilities.Delay(0.25, function()
			TweenService:Create(clone, TweenInfo.new(0.5), { Transparency = 1 }):Play()
		end)

		ItemDrop.Drop(v4.start, v4.goal, clone, v4.dtMultiplier, v4.gravity, v4.velocity, function(p, _, _)
			return rotation:Lerp(v5, p)
		end):andThen(function()
			clone:Destroy()
		end)
	end

	self.Model.ShieldMesh:Destroy()
end

function Animator:Initialize()
	local v = Animation.new({
		Track = self.Model.Animations.ShieldBroken,
		Target = self.Model.AnimationController,
		Preload = true
	})

	self.Executables = {
		ShieldBroken = function()
			v:Play(0.5)
			self.Model.PrimaryPart.Break:Play()
			self:_popShield()
		end
	}
end

return Animator