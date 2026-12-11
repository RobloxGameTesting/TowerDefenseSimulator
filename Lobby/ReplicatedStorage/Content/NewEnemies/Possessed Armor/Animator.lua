local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local v = {
	"LeftGauntlet",
	"RightGauntlet",
	"LeftPauldron",
	"RightPauldron",
	"Chestplate",
	"WaistArmor",
	"Helmet"
}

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

function Animator:_popArmor(instance)
	if not isLowQuality() then -- inferred equivalent call
		local clone = instance:Clone()
		clone.Transparency = 0
		clone.Parent = workspace.Trash
		local v2 = math.pow(-1, (math.random(0, 1))) * 2
		local v3 = math.pow(-1, (math.random(0, 1))) * 2
		local v4 = self.Model.HumanoidRootPart.CFrame * CFrame.new(v2, -1, -self.Speed * 2 + v3)

		local v5 = {
			start = clone.Position,
			goal = v4.Position,
			dtMultiplier = 4,
			gravity = -1.5,
			velocity = 3.5
		}

		local rotation = clone.CFrame.Rotation
		local v6 = rotation * CFrame.Angles(math.rad(v2 * 60), 0, (math.rad(v3 * 60)))

		TimescaleUtilities.Delay(0.25, function()
			TweenService:Create(clone, TweenInfo.new(0.5), { Transparency = 1 }):Play()
		end)

		ItemDrop.Drop(v5.start, v5.goal, clone, v5.dtMultiplier, v5.gravity, v5.velocity, function(p, _, _)
			return rotation:Lerp(v6, p)
		end):andThen(function()
			clone:Destroy()
		end)
	end

	instance:Destroy()
end

function Animator:Initialize()
	self._lastPoppedPiece = 0
	local connection = nil
	connection = self.Replicator:GetStateChangedSignal("Shield"):Connect(function(p)
		local count = #v

		if self._lastPoppedPiece >= #v then
			connection:Disconnect()
		end

		local lastPoppedPiece = math.clamp(math.floor(count * (1 - p / self.MaxShield)), 0, count)

		if self._lastPoppedPiece < lastPoppedPiece then
			self.Model.Head.Sound:Play()

			for i = 1, lastPoppedPiece - self._lastPoppedPiece do
				local v2 = v[self._lastPoppedPiece + i]
				local child = self.Model.Armor:FindFirstChild(v2)

				if child then
					self:_popArmor(child)
				end
			end

			self._lastPoppedPiece = lastPoppedPiece
		end
	end)
end

return Animator