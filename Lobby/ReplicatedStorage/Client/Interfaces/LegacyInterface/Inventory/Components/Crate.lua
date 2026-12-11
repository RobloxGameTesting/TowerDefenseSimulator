local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VRService = game:GetService("VRService")

if not RunService:IsRunning() then
	local function fn() end

	return { Start = fn, Stop = fn }
end

local UnboxingController = require(ReplicatedStorage.Client.Controllers.Shared.UnboxingController)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Streaming")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Asset = require(ReplicatedStorage.Shared.Modules.Asset)

local DepthOfField = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.DepthOfField)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local MusicController = require(ReplicatedStorage.Client.Controllers.Shared.MusicController)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local Render = require(ReplicatedStorage.Shared.Modules.Render)
local ScreenFlashStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.ScreenFlashStore)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local v

if workspace:WaitForChild("Type").Value == "Lobby" then
	v = workspace:WaitForChild("Lobby"):WaitForChild("Crate"):GetPivot()
else
	v = CFrame.new()
end

Sound:Register("Crate", {
	Properties = { Volume = 2 }
})

local v2 = {
	Zoom = Sound:Template("Crate", 5446303515),
	Reveal = Sound:Template("Crate", 5446303189)
}

local v3 = { "Camera", "Item", "Root" }

local v4 = {}
local function getCrateSounds(name)
	if v4[name] then
		return v4[name]
	end

	local asset = Asset("NewCrates", name)
	local sounds = asset and asset.Sounds

	if not sounds then
		return nil
	end

	local result = {}

	for k, sound in sounds do
		result[k] = Sound:Template("Crate", sound)
	end

	v4[name] = result
	return result
end

local v5 = Maid.new()
local Crate = {}

local controller = MusicController.CreateController("Crate", nil, "Music")

function Crate.Start(_, data)
	local troop = data.Troop
	local skin = data.Skin
	local name = data.Name

	assert(name, "Crate name is nil")
	local asset = Asset("NewCrates", name)

	if not asset then
		return error("Crate asset not found: " .. name)
	end

	local v6 = Signal.new()
	local currentCamera = workspace.CurrentCamera
	currentCamera.CameraType = Enum.CameraType.Scriptable

	ScreenFlashStore.fadeIn(TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)):await()

	channel:FireServer("SelectTower", troop, skin)

	Asset("Troops", troop)
	local asset2 = Asset("TroopsModel", troop, skin)
	local v7 = Asset("Troops", troop).Properties.SkinData[skin]
	local v8 = not v7 and "Common" or Enum2.SkinRarity.ToString(v7.Rarity)

	local clone = nil
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = 0.1
	v5:Mark(numberValue)

	numberValue.Changed:Connect(function(p)
		if clone then
			clone:ScaleTo(p)
		end
	end)

	if asset2 then
		clone = asset2:Clone()
		clone.Parent = currentCamera
		clone:ScaleTo(0.1)

		local animationController = clone:FindFirstChild("AnimationController")

		if animationController and asset2:WaitForChild("Animations"):FindFirstChild("Idle") then
			Animation.new({
				Target = animationController,
				Properties = { Looped = true },
				Track = asset2:WaitForChild("Animations"):WaitForChild("Idle"):WaitForChild(0)
			}):Play()
		end

		v5:Mark(clone)
	end

	local model = asset.Model
	local clone2

	if model then
		clone2 = model:Clone()
		clone2.Parent = workspace

		clone2:PivotTo(v)

		if asset.VFX then
			local clone3 = asset.VFX:Clone()
			clone3:PivotTo(clone2:GetPivot())
			clone3.Parent = clone2
		end

		for _, part in pairs(clone2:GetDescendants()) do
			if not (part:IsA("BasePart") and table.find(v3, part.Name)) then
				continue
			end

			part.Transparency = 1
		end

		v5:Mark(clone2)
	else
		clone2 = nil
	end

	local animationController = clone2:WaitForChild("AnimationController")

	local v9 = Animation.new({
		Id = asset.Animation,
		Properties = { Looped = false },
		Target = animationController
	})

	v9.Camera = clone2:WaitForChild("Camera")
	v9:Play()

	if asset.MasterSound then
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://" .. tostring(asset.MasterSound)
		sound.Volume = 1
		sound.Parent = clone2
		sound:Play()
		v5:Mark(sound)
	end

	Render:Add("Camera", Enum.RenderPriority.First, function()
		currentCamera.CameraType = Enum.CameraType.Scriptable

		if not VRService.VREnabled then
			currentCamera.CFrame = v9.Camera.CFrame
		end
	end)

	v5:Mark(v9.Controller:GetMarkerReachedSignal("Emit"):Connect(function(childName)
		local v10

		if childName == "" then
			v10 = clone2.PrimaryPart
		else
			v10 = clone2:FindFirstChild(childName, true)
		end

		if v10 then
			EmitterManager.manualEmit(v10)
		end
	end))

	v5:Mark(v9.Controller:GetMarkerReachedSignal("Toggle"):Connect(function(value)
		local v10, v11 = unpack(value:split(":"))
		local v12 = v11 == nil or v11 == "true"

		local child = clone2:FindFirstChild(v10, true)

		if child then
			EmitterManager.toggle(child, v12)
		end
	end))

	local function getRarityAsset(instance) -- 2 equivalent calls inferred from this helper
		return instance:FindFirstChild(v8, true) or instance:FindFirstChild(v8 .. "_Active", true)
	end

	v5:Mark(v9.Controller:GetMarkerReachedSignal("EmitRarity"):Connect(function(childName)
		local v10

		if childName == "" then
			v10 = clone2
		else
			v10 = clone2:FindFirstChild(childName, true)
		end

		if not v10 then
			return
		end

		local rarityAsset = getRarityAsset(v10) -- inferred equivalent call

		if rarityAsset then
			EmitterManager.manualEmit(rarityAsset)
		end
	end))

	v5:Mark(v9.Controller:GetMarkerReachedSignal("ToggleRarity"):Connect(function(value)
		local v10, v11 = unpack(value:split(":"))
		local v12 = v11 == nil or v11 == "true"
		local v13

		if v10 == "" then
			v13 = clone2
		else
			v13 = clone2:FindFirstChild(v10, true)
		end

		if not v13 then
			return
		end

		local rarityAsset = getRarityAsset(v13) -- inferred equivalent call

		if rarityAsset then
			EmitterManager.toggle(rarityAsset, v12)
		end
	end))

	v5:Mark(v9.Controller:GetMarkerReachedSignal("Reveal"):Connect(function()
		local humanoidRootPart = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart

		local item = clone2:FindFirstChild("Item", true) or clone2:WaitForChild("Item")
		clone.PrimaryPart = humanoidRootPart

		TweenService:Create(numberValue, TweenInfo.new(1, Enum.EasingStyle.Sine), { Value = 0.8 }):Play()

		Render:Add("Item", Enum.RenderPriority.First, function()
			if not (clone and item) then
				return
			end

			local v10

			if item:IsA("Attachment") then
				v10 = item.WorldCFrame
			else
				v10 = item.CFrame
			end

			clone:SetPrimaryPartCFrame(v10)
		end)
	end))

	v5:Mark(v9.Controller:GetMarkerReachedSignal("Sound"):Connect(function(p)
		local crateSounds = getCrateSounds(name)
		local v10 = v2[p] or crateSounds and crateSounds[p]

		return v10 and v10:Play()
	end))

	v5:Mark(v9.Controller:GetMarkerReachedSignal("Freeze"):Connect(function()
		v9:Pause()
		v2.Zoom:Play()

		if not asset2 then
			task.defer(function()
				Crate:Stop()
				v6:Fire()
			end)

			return
		end

		if clone then
			TweenService:Create(
				numberValue,
				TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0.4),
				{ Value = 0.1 }
			):Play()

			task.delay(0.6000000000000001, function()
				clone.Parent = nil
			end)
		end

		local metadataForReward, v10 = UnboxingController.GetMetadataForReward("Skin", troop, skin)
		local finished = v10.finished

		function v10.finished()
			Crate:Stop()
			v6:Fire()

			if finished then
				finished()
			end
		end

		UnboxingController.Present(metadataForReward, v10)
	end))

	DepthOfField:Enable(TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		FarIntensity = 1,
		FocusDistance = 0,
		InFocusRadius = 8,
		NearIntensity = 0
	})

	ScreenFlashStore.fadeOut(TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In))

	if asset.MusicName and MusicController.Tracks[asset.MusicName] then
		controller:Play(asset.MusicName)

		v5:Mark(function()
			controller:Stop()
		end)
	end

	return Promise.new(function(callback)
		local connection = nil
		connection = v6:Connect(function()
			connection:Disconnect()
			callback()
		end)
	end)
end

function Crate:Stop()
	local blur = Lighting:FindFirstChild("Blur")

	if blur then
		TweenService:Create(blur, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Size = 0
		}):Play()
	end

	Sound("Swoosh"):Play()

	v5:Sweep()

	Render:Remove("Item")
	Render:Remove("Camera")

	local currentCamera = workspace.CurrentCamera

	currentCamera.CameraType = Enum.CameraType.Custom
	currentCamera.CameraSubject = game.Players.LocalPlayer.Character

	DepthOfField:Disable(TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out))
end

return Crate