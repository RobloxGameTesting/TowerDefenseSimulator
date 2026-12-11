local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local function tix()
	local tix2 = ReplicatedStorage.Assets.Effects.Client.Tix

	for _ = 1, 115 do
		local pig = workspace:FindFirstChild("Pig")

		if pig then
			local clone = tix2:Clone()
			TweenService:Create(clone.Part, TweenInfo.new(1), { Transparency = 0 }):Play()

			for _, child in clone.Part:GetChildren() do
				local v = child
				pcall(function()
					TweenService:Create(v, TweenInfo.new(1), { Transparency = 0 }):Play()
				end)
			end

			local attachment = Instance.new("Attachment")
			attachment.Parent = clone.Part
			local vectorForce = Instance.new("VectorForce")
			vectorForce.Attachment0 = attachment
			vectorForce.RelativeTo = Enum.ActuatorRelativeTo.World
			vectorForce.Force = Vector3.new(0, 1, 0) * (clone.Part.AssemblyMass * (workspace.Gravity * 0.7))
			vectorForce.Parent = clone.Part
			clone:PivotTo(pig.Main.Spawn.WorldCFrame * CFrame.new(0, math.random(1, 5), 0) * CFrame.Angles(0, math.rad((math.random(-180, 180))), 0))

			clone.Parent = pig
			task.delay(3, function()
				if not clone.Parent then
					return
				end

				clone.Part.Anchored = true
				clone.Part.AssemblyLinearVelocity = Vector3.new()
				clone.Part.AssemblyAngularVelocity = Vector3.new()
			end)
			TimescaleUtilities.Wait(0.06)
		else
			task.wait()
		end
	end
end

local GameMasterOverride = {}

function GameMasterOverride.init(state)
	state.fireEffects = {}
	state.fireEffects.FlashLower = state.Model:WaitForChild("FlashLower").Attachment
	state.fireEffects.FlashMax = state.Model:WaitForChild("FlashMax").Attachment
end

function GameMasterOverride.fire(object, instance)
	if not object._ads then
		object._ads = true
		object._currentADS = object:_playAnimation("ADS")
	end

	if object._adsDelay then
		task.cancel(object._adsDelay)
	end

	object._adsDelay = task.spawn(function()
		object:Delay(4)
		object._ads = false
		object._currentADS:Stop()
		object:_playAnimation("ADS_IDLE")
	end)

	local v = {
		["0"] = { Color3.fromRGB(255, 0, 187), Color3.fromRGB(241, 115, 255) },
		["4"] = { Color3.fromRGB(255, 115, 0), Color3.fromRGB(255, 228, 139) }
	}

	local level = object:GetLevel()
	local v2 = level >= 4
	object._fireNumber = (object._fireNumber or 1) + 1

	if object._fireNumber > ({
		["0"] = 1,
		["1"] = 1,
		["2"] = 2,
		["3"] = 4,
		["4"] = 4
	})[tostring(level)] then
		object._fireNumber = 1
	end

	if object._lastAnimation then
		object._lastAnimation:Stop(0)
	end

	local child = object.Model.Weapon:FindFirstChild(`Fire{object._fireNumber}`, true)
	local fireEffect = object.fireEffects[v2 and "FlashMax" or "FlashLower"]

	if child and fireEffect.Parent then
		fireEffect.CFrame = CFrame.new(0, 0, -child.Size.Z / 2)
		fireEffect.Parent = child
		local v3

		if level == 4 then
			v3 = object.Model.HitMax
		else
			v3 = object.Model.HitLower
		end

		local attachment = v3.Attachment

		local v4 = v[tostring(level)] or v["0"]

		local vector3 = Vector3.new(math.random(-5, 5) / 10, math.random(-5, 5) / 10, math.random(-5, 5) / 10)

		Laser:Bolt({
			Start = fireEffect.WorldPosition,
			Pos = instance.PrimaryPart.Position + vector3,
			ColorLerp1 = v4[1],
			ColorLerp2 = v4[2],
			Transparency = 0,
			Fade = 0.16,
			Size = 0.1,
			Type = "Fade",
			Zero = true,
			Offset = 1.25
		})

		attachment.WorldPosition = instance.PrimaryPart.Position + vector3

		object._soundPools = object._soundPools or {}
		local sound = object.Model.HumanoidRootPart[v2 and "MaxShoot" or "Shoot"]

		if sound and sound:IsA("Sound") then
			if SoundService:FindFirstChild("Towers") then
				sound.SoundGroup = SoundService.Towers
			end

			local v5 = object._soundPools[sound]

			if not v5 then
				local v6 = string.match(sound.SoundId or "", "%d+")
				local id = v6 and tonumber(v6)

				if id then
					v5 = SoundPool.new({
						id = id,
						parent = object.Model.HumanoidRootPart,
						volume = sound.Volume,
						size = 6,
						audioGroup = "Towers"
					})

					object._soundPools[sound] = v5
				end
			end

			if v5 then
				local playbackSpeed = sound:GetAttribute("PlaybackSpeed") or sound.PlaybackSpeed or 1

				v5:play({
					playbackSpeed = Random.new():NextNumber(playbackSpeed * 0.9, playbackSpeed * 1.2),
					volume = sound.Volume
				})
			end
		end

		fireEffect.PointLight.Enabled = true
		TweenService:Create(fireEffect.PointLight, TweenInfo.new(0.01), { Brightness = 3 }):Play()

		object:Delay(0.01, function()
			TweenService:Create(
				fireEffect.PointLight,
				TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Brightness = 0 }
			):Play()
		end)

		EmitterManager.manualEmit(attachment)
		EmitterManager.manualEmit(fireEffect)
	end

	object._lastAnimation = object:_playAnimation(`Fire{object._fireNumber}`, 0)
end

function GameMasterOverride.backup(object)
	object._soundPools = object._soundPools or {}
	local summonMax = object:GetLevel() == 4 and object.Model.HumanoidRootPart.SummonMax
		or object.Model.HumanoidRootPart.Summon

	if summonMax and summonMax:IsA("Sound") then
		if SoundService:FindFirstChild("Towers") then
			summonMax.SoundGroup = SoundService.Towers
		end

		local v = object._soundPools[summonMax]

		if not v then
			local v2 = string.match(summonMax.SoundId or "", "%d+")
			local id = v2 and tonumber(v2)

			if id then
				v = SoundPool.new({
					id = id,
					parent = object.Model.HumanoidRootPart,
					volume = summonMax.Volume,
					size = 2,
					audioGroup = "Towers"
				})

				object._soundPools[summonMax] = v
			end
		end

		if v then
			v:play({ playbackSpeed = GameState.TimeScale, volume = summonMax.Volume })
		end
	end

	object:_playAnimation("Summon", 0)
end

function GameMasterOverride.piggyBank(p)
	if workspace:FindFirstChild("Pig") then
		return
	end

	local clone = ReplicatedStorage.Assets.Effects.Client.Pig:Clone()

	for _, sound in clone:GetDescendants() do
		if sound:IsA("Sound") then
			sound.SoundGroup = SoundService.Towers
		end
	end

	local position = p.Model.PrimaryPart.Position
	local v = CFrame.new(position) * CFrame.new(0, clone:GetExtentsSize().Y / 2 + 18, 0)
	local v2 = CFrame.new(position) * CFrame.new(0, clone:GetExtentsSize().Y / 2 + 60, 0)
	local cframeValue = Instance.new("CFrameValue")
	cframeValue.Value = v2
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = 500
	local numberValue2 = Instance.new("NumberValue")
	numberValue2.Value = 500
	cframeValue.Changed:Connect(function()
		clone:PivotTo(cframeValue.Value * CFrame.Angles(math.rad(numberValue.Value / 100), 0, 0) * CFrame.Angles(0, math.rad(numberValue2.Value / 4), 0))
	end)
	spr.target(numberValue2, 0.3, 0.35, { Value = 100 })
	spr.target(numberValue, 0.4, 0.4, { Value = 0 })
	spr.target(cframeValue, 0.7, 0.7, { Value = v })
	clone.Parent = workspace
	clone.Main.PointLight.Enabled = true
	TimescaleUtilities.Delay(4, function()
		TweenService:Create(
			clone.Main.PointLight,
			TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{ Brightness = 5 }
		):Play()
		numberValue:Destroy()
		numberValue2:Destroy()
		cframeValue:Destroy()
		task.spawn(function()
			clone.Main.Intro:Play()
			clone.Main.Intro.Ended:Wait()
			clone.Main.Loop:Play()
		end)

		local success, result = pcall(tix)

		if not success then
			warn(result)
		end

		TimescaleUtilities.Delay(0.25, function()
			TweenService:Create(
				clone.Main.PointLight,
				TweenInfo.new(5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Brightness = 0 }
			):Play()
			clone.Main.Loop:Stop()
			clone.Main.Stop:Play()
			TimescaleUtilities.Wait(4)
			local clone2 = clone.Explosion:Clone()
			clone2.Poof:Play()
			TimescaleUtilities.Wait(0.2)
			clone2.Parent = workspace
			clone:Destroy()
			EmitterManager.manualEmit(clone2)
		end)
	end)
end

return GameMasterOverride