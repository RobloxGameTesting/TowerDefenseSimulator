local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://137269319964390"

local sound2 = Instance.new("Sound")
sound2.SoundId = "rbxassetid://84409020127285"

ContentProvider:PreloadAsync({ sound, sound2 })

local function IceRocket(position, position2)
	local renderSteppedConnection = nil
	local total = 0

	local iceRocket = Instance.new("Model")
	iceRocket.Name = "IceRocket"

	local clone = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.Shards:GetChildren()[math.random(1, 2)]:Clone()

	local clone2 = sound2:Clone()
	clone2.Volume = 2.5
	clone2.PlaybackSpeed = Random.new():NextNumber(0.86, 1)

	clone2.Parent = clone
	clone2:Play()
	clone2.Ended:Connect(function()
		clone2:Destroy()
	end)

	clone.Parent = iceRocket
	iceRocket:ScaleTo(1)

	iceRocket.Parent = workspace

	local number = Random.new():NextNumber(0.8, 1)

	local v = CFrame.new()
	local RunService = game:GetService("RunService")
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale / number

		if iceRocket and iceRocket.Parent and not (total >= 1) then
			local cframe = CFrame.new(math.noise(total * number) * 45, math.noise(total * number * 2) * 25, 0)

			local lerped = position:Lerp(position2, total)

			local v2 = CFrame.new(lerped) * cframe

			local v3 = (v.Position - v2.Position).Unit * 2

			iceRocket:PivotTo(CFrame.new(v2.Position, v2.Position - v3) * CFrame.Angles(1.5707963267948966, 0, 0))

			v = v2
		else
			if iceRocket and iceRocket.Parent then
				Shaker:Shake({ 0.5, 30, 0, 1.5 }, 0.1, 0.7)

				EmitterManager.Emit("FrostExplosion", CFrame.new(position2), 5)

				local clone3 = sound:Clone()
				clone3.Volume = 1
				clone3.PlaybackSpeed = Random.new():NextNumber(0.86, 1)

				clone3.Parent = clone
				clone3:Play()
				clone3.Ended:Connect(function()
					clone3:Destroy()
				end)

				for _, descendant in pairs(iceRocket:GetDescendants()) do
					if descendant:IsA("BasePart") then
						descendant.Transparency = 1
					elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
						descendant.Enabled = false
					end
				end

				game.Debris:AddItem(iceRocket, 2)
			end

			renderSteppedConnection:Disconnect()
		end
	end)
end

return function(instance)
	local rockBridge = instance:FindFirstChild("RockBridge", true)
	local realRockBridge = instance:FindFirstChild("RealRockBridge", true)

	if not (rockBridge and realRockBridge) then
		warn("Rock not found")
		return
	end

	local random = Random.new()
	task.spawn(function()
		for _ = 1, 4 do
			local number = random:NextNumber(-6, 6)
			local number2 = random:NextNumber(-6, 6)
			local number3 = random:NextNumber(-6, 6)

			IceRocket(
				(instance.ProjectileStart.CFrame * CFrame.new(number, number2, number3)).Position,
				(rockBridge:GetPivot() * CFrame.new(number * 2, number2 * 2, number3 * 2)).Position
			)

			TimescaleUtilities.Wait(0.13)
		end
	end)

	TimescaleUtilities.Wait(0.8)

	for _, part in rockBridge:GetChildren() do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end

	local track = rockBridge.AnimationController:LoadAnimation(rockBridge.Fall)
	track:Play(0)

	rockBridge.Rock.Sound:Play()

	track:GetMarkerReachedSignal("Explosion"):Connect(function()
		for _, part in realRockBridge:GetChildren() do
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end

		EmitterManager.manualEmit(instance:WaitForChild("RockEffects"))
		Shaker:Shake({ 1, 30, 0, 1.5 }, 0.1, 3)

		for _, part in rockBridge:GetChildren() do
			if part:IsA("BasePart") then
				part.Transparency = 1
			end
		end
	end)

	return function()
		for _, part in realRockBridge:GetChildren() do
			if part:IsA("BasePart") then
				part.Transparency = 1
			end
		end

		for _, part in rockBridge:GetChildren() do
			if not part:IsA("BasePart") then
				continue
			end

			part.Transparency = 0
			part.CanCollide = true
		end
	end
end