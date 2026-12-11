local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local Events = script.Events
local channel = NewNetwork.Channel("Outpost32Map")

local v = {}
local v2 = nil

TagReplicator.hook("Outpost32", function(_, object)
	local function update()
		for childName, v3 in object:WaitForState("States") do
			if v3 then
				if not v[childName] then
					local module = require(Events:WaitForChild(childName))
					v[childName] = module(v2)
				end
			elseif v[childName] then
				v[childName](v2)
				v[childName] = nil
			end
		end
	end

	update()
	object:GetStateChangedSignal("States"):Connect(update)
end)

local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://84409020127285"

local sound2 = Instance.new("Sound")
sound2.SoundId = "rbxassetid://137269319964390"

local junk = Instance.new("Folder")
junk.Name = "Junk"
junk.Parent = workspace

local function IceRocket(p, position)
	local renderSteppedConnection = nil
	local total = 0

	local iceRocket = Instance.new("Model")
	iceRocket.Name = "IceRocket"

	local clone = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.Shards:GetChildren()[math.random(1, 2)]:Clone()

	local clone2 = sound:Clone()
	clone2.Volume = 1
	clone2.PlaybackSpeed = Random.new():NextNumber(0.86, 1)

	clone2.Parent = clone
	clone2:Play()
	clone2.Ended:Connect(function()
		clone2:Destroy()
	end)

	clone.Color = Color3.fromRGB(0, 157, 255)
	clone.Transparency = 0

	clone.Parent = iceRocket
	iceRocket:ScaleTo(1.1)
	iceRocket.Parent = workspace

	local number = Random.new():NextNumber(0.4, 1)

	return TypedPromise.new(function(callback)
		local v3 = CFrame.new()
		local RunService2 = game:GetService("RunService")
		renderSteppedConnection = RunService2.RenderStepped:Connect(function(dt)
			total += dt * GameState.TimeScale / number

			if iceRocket and iceRocket.Parent and not (total >= 1) then
				local cframe = CFrame.new(math.noise(total * number) * 14, math.noise(total * number * 2) * 25, 0)
				local lerped = p:Lerp(position, total)
				local v4 = CFrame.new(lerped) * cframe
				local v5 = (v3.Position - v4.Position).Unit * 2

				iceRocket:PivotTo(CFrame.new(v4.Position, v4.Position - v5) * CFrame.Angles(1.5707963267948966, 0, 0))

				v3 = v4
			else
				if iceRocket and iceRocket.Parent then
					Shaker:Shake({ 0.5, 30, 0, 1.5 }, 0.1, 0.7)

					EmitterManager.Emit("SnowExplosion", CFrame.new(position), 5)

					local clone3 = sound2:Clone()
					clone3.Volume = 0.5
					clone3.PlaybackSpeed = Random.new():NextNumber(0.86, 1)

					clone3.Parent = clone
					clone3:Play()
					clone3.Ended:Connect(function()
						clone3:Destroy()
					end)

					for _, descendant in pairs(iceRocket:GetDescendants()) do
						if descendant:IsA("BasePart") then
							descendant.Transparency = 1
						elseif
							descendant:IsA("ParticleEmitter")
							or descendant:IsA("Trail")
							or descendant:IsA("Beam")
						then
							descendant.Enabled = false
						end
					end

					game.Debris:AddItem(iceRocket, 2)
				end

				callback()
				renderSteppedConnection:Disconnect()
			end
		end)
	end)
end

local v3 = {}

channel:onEvent("WallDamage", function(instance)
	local baseCoolor = instance:FindFirstChild("BaseCoolor", true)

	if baseCoolor then
		if v3[baseCoolor] then
			v3[baseCoolor]:Disconnect()
			v3[baseCoolor] = nil
		end

		local numberValue = Instance.new("NumberValue")
		numberValue.Value = 0.9
		TweenService:Create(numberValue, TweenInfo.new(0.09), { Value = 0.3 }):Play()
		TimescaleUtilities.Delay(0.09, function()
			TweenService:Create(
				numberValue,
				TweenInfo.new(1.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Value = 0.9 }
			):Play()
		end)

		local total = 0
		v3[baseCoolor] = RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total >= 3.1 then
				v3[baseCoolor]:Disconnect()
				v3[baseCoolor] = nil
			end

			baseCoolor.Transparency = NumberSequence.new(numberValue.Value)
		end)
	end
end)

local function wallDestroyed(folder)
	for _, beam in folder:GetDescendants() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Color = ColorSequence.new(Color3.fromRGB(255, 10, 92))

		task.spawn(function()
			for _ = 1, 6 do
				TimescaleUtilities.Wait(0.1)
				beam.Enabled = false
				TimescaleUtilities.Wait(0.1)
				beam.Enabled = true
				TimescaleUtilities.Wait(0.05)
			end

			beam.Enabled = false
		end)
	end

	local baseCoolor = folder:FindFirstChild("BaseCoolor", true)

	if baseCoolor then
		if v3[baseCoolor] then
			v3[baseCoolor]:Disconnect()
			v3[baseCoolor] = nil
		end

		local numberValue = Instance.new("NumberValue")
		numberValue.Value = 0.9
		TweenService:Create(numberValue, TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
			Value = 0.3
		}):Play()

		local total = 0
		v3[baseCoolor] = RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total >= 3.1 then
				v3[baseCoolor]:Disconnect()
				v3[baseCoolor] = nil
			end

			baseCoolor.Transparency = NumberSequence.new(numberValue.Value)
		end)
	end
end

channel:onEvent("WallDestroyed", wallDestroyed)

channel:onEvent("FreezeEffect", function(position)
	IceRocket(position + Vector3.new(math.random(-80, 80), math.random(60, 120), math.random(-80, 80)), position):andThen(function()
		local clone = ReplicatedStorage.Assets.Effects.Client.IceCrack:Clone()

		local clone2 = ReplicatedStorage.Assets.Effects.Client.IceShards:Clone()
		clone2.Size = Vector3.new(1, 1, 1)
		clone2.CFrame = CFrame.new(position) * CFrame.Angles(0, math.rad((math.random(0, 360))), 0) * CFrame.new(0, -1, 0)

		clone.Size = Vector3.new(0, 0, 0)

		local v4 = math.random(4, 6)
		local number = Random.new():NextNumber(0.3, 2)

		clone.Position = position - Vector3.new(0, 1, 0)

		TweenService:Create(clone, TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
			Position = position + Vector3.new(0, 0.1, 0),
			Size = Vector3.new(v4, number, v4)
		}):Play()

		TweenService:Create(clone2, TweenInfo.new(1.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
			CFrame = CFrame.new(position) * CFrame.Angles(0, math.rad((math.random(0, 360))), 0),
			Size = Vector3.new(v4 * 2, number, v4 * 2)
		}):Play()

		EffectsController.Radius(CFrame.new(position), 14)

		TimescaleUtilities.Delay(15, function()
			TweenService:Create(clone2, TweenInfo.new(6, Enum.EasingStyle.Linear), {
				Transparency = 1,
				Size = Vector3.new(0, 0, 0)
			}):Play()

			TimescaleUtilities.CleanUp(clone2, 6)
		end)

		clone2.Parent = junk
		clone.Parent = junk
	end)
end)

channel:onEvent("BeamWall", function(p, instance)
	if instance:GetAttribute("Dead") then
		return
	end

	IceRocket(v2.ProjectileStart.Position, p):andThen(function()
		wallDestroyed(instance)
	end)
end)

return function(instance, object)
	local dangerZone = instance:WaitForChild("DangerZone")
	local highlight = dangerZone:WaitForChild("Highlight")

	v2 = instance

	junk:ClearAllChildren()

	object:Mark(dangerZone.DescendantAdded:Connect(function(part)
		if not part:IsA("BasePart") then
			return
		end

		part.Transparency = 0.99
	end))

	object:Mark(dangerZone.DescendantRemoving:Connect(function(part)
		if not part:IsA("BasePart") then
			return
		end

		part.Transparency = 1
	end))

	for _, part in dangerZone:GetDescendants() do
		if part:IsA("BasePart") then
			part.Transparency = 0.99
		end
	end

	object:Mark(RunService.RenderStepped:Connect(function()
		highlight.FillTransparency = (math.sin(tick() * 4) * 0.5 + 0.5) * 0.5 + 0.5
	end))

	for _, model in instance:WaitForChild("Environment"):WaitForChild("Radars"):GetChildren() do
		if not model:IsA("Model") then
			continue
		end

		local animation = model:WaitForChild("Animation")
		model:WaitForChild("AnimationController"):WaitForChild("Animator"):LoadAnimation(animation):Play()
	end
end