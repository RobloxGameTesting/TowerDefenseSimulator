local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
require(ReplicatedStorage.Shared.Modules.EmitterManager)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)

require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
require(ReplicatedStorage.Shared.Modules.Projectile)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local HeatwaveOverlay = ReplicatedStorage.Assets.Effects.Client.HeatwaveOverlay
local HeatwaveEffect = ReplicatedStorage.Assets.Effects.Client.HeatwaveEffect

local v = CFrame.new() * CFrame.Angles(0, 0, 1.5707963267948966)

local function playSoundTween(p: number, head)
	local create = Create("Sound", {
		SoundId = "rbxassetid://101505146282268",
		Volume = 0.5,
		Parent = head
	})

	create:Play()
	NewTween(create, TweenInfo.new(p + 1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), function(p2)
		create.Volume = (-math.abs(p2 * 2 - 1) + 1) * 0.5
	end, function()
		create:Destroy()
	end)
end

local function playColorCorrectionTween(p: number)
	local create = Create("ColorCorrectionEffect", { Parent = Lighting })
	create:AddTag("DONT_TOUCH")

	NewTween(create, TweenInfo.new(p + 1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), function(p2)
		local v2 = -math.abs(p2 * 2 - 1) + 1

		create.Contrast = math.lerp(0, 0.2, v2)
		create.Saturation = math.lerp(0, 0.15, v2)
		create.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(198, 152, 108), v2)
	end, function()
		create:Destroy()
	end)
end

local function playOverlayTransparencyTween(p: number, folder)
	NewTween(folder, TweenInfo.new(p + 1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), function(p2)
		local v2 = -math.abs(p2 * 2 - 1) + 1

		for _, beam in folder:GetDescendants() do
			if beam:IsA("Beam") then
				beam.LocalTransparencyModifier = 1 - v2
			end
		end
	end, function()
		folder:Destroy()
	end)
end

return {
	OnUse = function(p)
		local playerByUserId = Players:GetPlayerByUserId(p.Context.playerId)
		local currentCamera = workspace.CurrentCamera

		return TypedPromise.new(function(callback, callback2)
			if not playerByUserId then
				callback2("Invalid player")
				return
			end

			if not (playerByUserId.Character and playerByUserId.Character:FindFirstChild("RightHand")) then
				callback2("Invalid player character")
				return
			end

			local clone = HeatwaveEffect:Clone()
			local clone2 = HeatwaveOverlay:Clone()

			clone.Parent = workspace.Terrain
			clone2.Parent = workspace.Terrain

			local lastTime = tick()
			local _ = tick() + 6

			local renderSteppedConnection = RunService.RenderStepped:Connect(function()
				local _ = tick() - lastTime
				local cframe = currentCamera.CFrame
				local cframe2 = playerByUserId.Character
					and CFrame.new(playerByUserId.Character.PrimaryPart.CFrame.Position)
					or CFrame.new()

				clone.DarkSmoke.CFrame = cframe2 * CFrame.new(25, 0, 0) * CFrame.Angles(0, 1.5707963267948966, 0)

				clone.Tumbleweeds.CFrame = cframe2 * v * CFrame.new(0, 0, -25)

				clone2.CFrame = cframe * CFrame.new(0, -3.4, -5) * CFrame.Angles(0, -1.5707963267948966, 0)
			end)

			playSoundTween(6, playerByUserId.Character.Head)
			playColorCorrectionTween(6)
			playOverlayTransparencyTween(6, clone2)

			TimescaleUtilities.Delay(6, function()
				renderSteppedConnection:Disconnect()
				clone2:Destroy()
				callback()

				task.defer(function()
					for _, emitter in clone:GetDescendants() do
						if emitter:IsA("ParticleEmitter") then
							emitter.Rate = 0
						end
					end
				end)

				task.wait(6)
				clone:Destroy()
			end)
		end)
	end
}