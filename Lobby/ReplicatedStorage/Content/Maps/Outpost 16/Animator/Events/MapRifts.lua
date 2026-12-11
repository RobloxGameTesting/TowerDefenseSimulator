local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local GlitchScreenStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.GlitchScreenStore)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local random = Random.new()

local sound_2 = Instance.new("Sound")
sound_2.SoundId = "rbxassetid://137269319964390"

local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://84409020127285"

local sound2 = Instance.new("Sound")
sound2.SoundId = "rbxassetid://85772790444280"

local function createSound(p) -- 4 equivalent calls inferred from this helper
	local sound3 = Instance.new("Sound")
	sound3.SoundId = "rbxassetid://" .. tostring(p)
	sound3.Parent = SoundService
	return sound3
end

local sound3 = createSound(93869978440702) -- inferred equivalent call
local sound4 = createSound(136466284570865) -- inferred equivalent call
local sound5 = createSound(102370030378314) -- inferred equivalent call
local v = { sound3, sound4, sound5 }
local sound6 = createSound(100215186043603) -- inferred equivalent call
local Projectile = ReplicatedStorage.Assets.Effects.Mob.Drakobloxxer.Projectile

local function createDing(position)
	local ding = Instance.new("Part")
	ding.Name = "Ding"
	ding.BottomSurface = Enum.SurfaceType.Smooth
	ding.CFrame = CFrame.new(0, 500, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	ding.CanCollide = false
	ding.CanQuery = false
	ding.CanTouch = false
	ding.Size = Vector3.new(1, 1, 1)
	ding.TopSurface = Enum.SurfaceType.Smooth
	ding.Transparency = 1

	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "BillboardGui"
	billboardGui.Active = true
	billboardGui.Brightness = 12
	billboardGui.Size = UDim2.new(10, 100, 10, 100)
	billboardGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "ImageLabel"
	imageLabel.Image = "rbxassetid://8120666025"
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	imageLabel.BackgroundTransparency = 1
	imageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
	imageLabel.BorderSizePixel = 0
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.Size = UDim2.fromScale(1, 1)

	local uiScale = Instance.new("UIScale")
	uiScale.Name = "UIScale"
	uiScale.Scale = 1e-7
	uiScale.Parent = imageLabel

	imageLabel.Parent = billboardGui

	billboardGui.Parent = ding

	local clone = ding:Clone()
	clone.Parent = workspace
	clone.Anchored = true
	clone.Position = position
	TweenService:Create(clone.BillboardGui.ImageLabel, TweenInfo.new(5, Enum.EasingStyle.Linear), {
		Rotation = 720
	}):Play()
	TweenService:Create(clone.BillboardGui.ImageLabel.UIScale, TweenInfo.new(0.08, Enum.EasingStyle.Linear), {
		Scale = 1.7
	}):Play()
	task.delay(0.09, function()
		TweenService:Create(clone.BillboardGui.ImageLabel.UIScale, TweenInfo.new(0.25, Enum.EasingStyle.Linear), {
			Scale = 0
		}):Play()
	end)

	TimescaleUtilities.CleanUp(clone, 5)
end

local function makeTransparency(folder, transparency: number) -- 4 equivalent calls inferred from this helper
	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		part.Transparency = transparency

		if transparency > 0.1 then
			part.CanCollide = false
		else
			part.CanCollide = true
		end
	end
end

local function toggleEmitters(folder, enabled)
	for _, effect in folder:GetDescendants() do
		if not (effect and (effect:IsA("ParticleEmitter") or effect:IsA("Trail") or effect:IsA("Beam"))) then
			continue
		end

		effect.Enabled = enabled
	end
end

local MapRifts = {}

function MapRifts.init(p)
	for _, part in p.Environment.SpinPoints:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end

		part.Transparency = 1
		part.CanCollide = false
	end

	for _, child in p.Environment.HitBuildings:GetChildren() do
		for _, child2 in child:GetChildren() do
			if child2.Name == "Building" then
				makeTransparency(child2, 1) -- inferred equivalent call
			end

			if child2.Name == "NonDamaged" then
				makeTransparency(child2, 0) -- inferred equivalent call
			end

			if child2.Name == "Effects" then
				toggleEmitters(child2, false)
			end

			if child2.Name ~= "Points" then
				continue
			end

			for _, part in child2:GetChildren() do
				if not part:IsA("BasePart") then
					continue
				end

				part.Transparency = 1
				part.CanCollide = false
			end
		end
	end
end

function MapRifts.spinProjectile(p)
	GameState.Replicator:Set("WaveGlitch", true)

	TimescaleUtilities.Delay(3.5, function()
		GameState.Replicator:Set("WaveGlitch", false)
	end)

	GlitchScreenStore.setEnabled(true)

	TimescaleUtilities.Delay(1, function()
		GlitchScreenStore.setEnabled(false)
	end)

	for i = 1, 6 do
		local v2 = {}

		for j = 1, #p.Environment.SpinPoints:GetChildren() do
			local part = p.Environment.SpinPoints:FindFirstChild((tostring(j)))

			if part and part:IsA("BasePart") then
				table.insert(
					v2,
					part.Position + Vector3.new(
						random:NextNumber(-20, 20),
						random:NextNumber(-20, 20),
						random:NextNumber(-20, 20)
					)
				)
			end
		end

		if i % 2 == 0 then
			for j = #v2, 1, -1 do
				v2[#v2 - j + 1] = v2[j]
			end
		end

		local number = random:NextNumber(5, 7)

		local v3 = CatRom.new(v2, 0.5, 0)

		local clone = p.Environment.RiftCrack:Clone()
		clone:ScaleTo(clone:GetScale() * 0.5)
		clone:PivotTo(CFrame.new(v3:SolvePosition(0)))
		clone.Parent = workspace.Trash
		EmitterManager.manualEmit(clone)

		TimescaleUtilities.CleanUp(clone, 4)

		local part = Instance.new("Part")
		part.Size = Vector3.new(1, 1, 1)
		part.Position = v3:SolvePosition(0)
		part.Anchored = true
		part.CanCollide = false
		part.Parent = workspace
		part.Transparency = 1

		local clone2 = sound6:Clone()
		clone2.Volume = 0.56
		clone2.Parent = part
		clone2.RollOffMaxDistance = 1000
		clone2.RollOffMinDistance = 0
		clone2.RollOffMode = Enum.RollOffMode.Linear
		clone2.PlaybackSpeed = Random.new():NextNumber(0.8, 1.2)
		clone2:Play()

		TimescaleUtilities.CleanUp(part, 9)

		local clone3 = Projectile:Clone()

		local clone4 = sound:Clone()
		clone4.Volume = 1
		clone4.Parent = clone3.Skull
		clone4:Play()
		clone4.PlaybackSpeed = Random.new():NextNumber(0.8, 0.9)

		clone3.Parent = workspace

		local total = 0
		local heartbeatConnection = nil

		local pointLight = Instance.new("PointLight")
		pointLight.Brightness = 3
		pointLight.Range = 60
		pointLight.Parent = clone3.Skull
		pointLight.Color = Color3.fromRGB(255, 0, 221)

		local clone5 = sound2:Clone()
		clone5.Parent = clone3.Skull
		clone5:Play()
		clone5.Looped = true
		clone5.RollOffMinDistance = 50
		clone5.RollOffMaxDistance = 180
		clone5.RollOffMode = Enum.RollOffMode.InverseTapered
		clone5.Volume = 1.1

		local v4 = Vector3.new(0, 0, 0)
		local v5 = Vector3.new(0, 0, 0)

		local lastTime = tick()

		local v6 = false

		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			local v7 = dt * GameState.TimeScale

			local v8 = (clone3.Skull.Position - v4) / v7
			v5 = v5:Lerp(v8, (math.clamp(v7 * 5, 0, 1)))

			local v9 = math.clamp(v5.Magnitude / 20, 0.5, 1.6)

			clone5.PlaybackSpeed = math.lerp(v9 + math.sin((tick() - lastTime) * 2) / 2.5, clone5.PlaybackSpeed, v7 * 4) * 0.7 * GameState.TimeScale

			total += v7 / number
			local v10 = math.clamp(total, 0, 1)

			if v10 >= 0.95 and not v6 then
				v6 = true

				local part2 = Instance.new("Part")
				part2.Size = Vector3.new(1, 1, 1)
				part2.Position = clone3.Skull.Position
				part2.Anchored = true
				part2.CanCollide = false
				part2.Parent = workspace
				part2.Transparency = 1

				local clone6 = v[random:NextInteger(1, #v)]:Clone()
				clone6.Volume = 0.78
				clone6.Parent = part2
				clone6.RollOffMaxDistance = 1000
				clone6.RollOffMinDistance = 0
				clone6.RollOffMode = Enum.RollOffMode.Linear
				clone6.PlaybackSpeed = Random.new():NextNumber(0.8, 1.2)
				clone6:Play()

				TimescaleUtilities.CleanUp(part2, 9)
			end

			if not (v10 >= 1) then
				clone3:PivotTo(CFrame.new(v3:SolvePosition(v10), v3:SolvePosition((math.clamp(v10 + 0.1, 0, 1)))))

				return
			end

			Shaker:Shake({ 1, 10, 0.01, 1 }, 0.2, 0.5)

			createDing(clone3.Skull.Position)

			local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
			colorCorrectionEffect.Parent = game.Lighting

			TweenService:Create(colorCorrectionEffect, TweenInfo.new(0.01), { Brightness = 0.4 }):Play()

			TimescaleUtilities.Delay(0.01, function()
				TweenService:Create(
					colorCorrectionEffect,
					TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = 0 }
				):Play()
			end)

			TimescaleUtilities.CleanUp(colorCorrectionEffect, 3)

			local clone6 = p.Environment.RiftCrack:Clone()
			clone6:PivotTo(CFrame.new(v3:SolvePosition(1)))
			clone6.Parent = workspace.Trash
			EmitterManager.manualEmit(clone6)

			TweenService:Create(
				pointLight,
				TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Brightness = 10 }
			):Play()

			TimescaleUtilities.Delay(0.1, function()
				TweenService:Create(
					pointLight,
					TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = 0 }
				):Play()
			end)

			heartbeatConnection:Disconnect()

			for _, descendant in clone3:GetDescendants() do
				if descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") or descendant:IsA("Beam") then
					descendant.Enabled = false
				end

				if descendant:IsA("BasePart") then
					descendant.Transparency = 1
				end

				if descendant:IsA("Sound") then
					descendant.PlayOnRemove = false
				end
			end

			TimescaleUtilities.CleanUp(clone6, 4)
			TimescaleUtilities.CleanUp(clone3, 4)
		end)

		v4 = clone3.Skull.Position

		TimescaleUtilities.Wait(random:NextNumber(0.5, 1))
	end
end

function MapRifts.runProjectile(p, p2: number)
	task.spawn(function()
		for _, child in p.Environment.HitBuildings[p2]:GetChildren() do
			local number = random:NextNumber(1.5, 2)

			TimescaleUtilities.Delay(number, function()
				if child.Name == "Building" then
					makeTransparency(child, 0) -- inferred equivalent call
				end

				if child.Name == "NonDamaged" then
					makeTransparency(child, 1) -- inferred equivalent call
				end

				if child.Name == "Effects" then
					toggleEmitters(child, true)
				end
			end)

			if child.Name ~= "Points" then
				continue
			end

			local start = child.Start
			local v2 = child.End

			local v3 = start.Position + Vector3.new(
				random:NextNumber(-15, 15),
				random:NextNumber(-15, 15),
				random:NextNumber(-15, 15)
			)

			local v4 = (start.Position + v2.Position) / 2 + Vector3.new(
				random:NextNumber(-20, 20),
				random:NextNumber(-50, 50),
				random:NextNumber(-20, 20)
			)

			local v5 = v4 + Vector3.new(
				random:NextNumber(-60, 60),
				random:NextNumber(-60, 60),
				random:NextNumber(-60, 60)
			)

			local v6 = Bezier.new(
				v3,
				v4,
				v5,
				v2.Position + Vector3.new(random:NextNumber(-5, 5), 0, random:NextNumber(-5, 5))
			)

			local clone = Projectile:Clone()

			local clone2 = sound:Clone()
			clone2.Volume = 1
			clone2.Parent = clone.Skull
			clone2:Play()
			clone2.PlaybackSpeed = Random.new():NextNumber(0.8, 0.9)

			clone.Parent = workspace

			local total = 0
			local heartbeatConnection = nil

			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				total += dt / number
				local v7 = math.clamp(total, 0, 1)

				if not (v7 >= 1) then
					clone:PivotTo(CFrame.new(v6:Get(v7), v6:Get((math.clamp(v7 + 0.1, 0, 1)))))

					return
				end

				Shaker:Shake({ 0.5, 10, 0.01, 1 }, 0.2, 0.5)

				local clone3 = p.Environment.Explosion:Clone()
				clone3:PivotTo(CFrame.new(v6:Get(1)))
				clone3.Parent = workspace.Trash
				EmitterManager.manualEmit(clone3)

				local clone4 = clone2:Clone()
				clone4.Volume = 1
				clone4.PlaybackSpeed = Random.new():NextNumber(0.9, 1)
				clone4.Parent = clone3.Explosion

				local pointLight = Instance.new("PointLight")
				pointLight.Brightness = 0
				pointLight.Range = 15
				pointLight.Parent = clone3.Explosion
				pointLight.Color = Color3.fromRGB(255, 0, 221)

				TweenService:Create(
					pointLight,
					TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = 10 }
				):Play()

				TimescaleUtilities.Delay(0.1, function()
					TweenService:Create(
						pointLight,
						TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Brightness = 0 }
					):Play()
				end)

				clone4:Play()

				heartbeatConnection:Disconnect()

				for _, descendant in clone:GetDescendants() do
					if descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") or descendant:IsA("Beam") then
						descendant.Enabled = false
					end

					if descendant:IsA("BasePart") then
						descendant.Transparency = 1
					end

					if descendant:IsA("Sound") then
						descendant:Destroy()
					end
				end

				TimescaleUtilities.CleanUp(clone3, 4)
				TimescaleUtilities.CleanUp(clone, 4)
			end)
			TimescaleUtilities.Wait(random:NextNumber(0.1, 0.3))
		end
	end)
end

MapRifts.waves = {
	[6] = function(p)
		MapRifts.runProjectile(p, 1)
	end,
	[7] = function(p)
		MapRifts.runProjectile(p, 2)
	end,
	[8] = function(p)
		MapRifts.runProjectile(p, 3)
		MapRifts.runProjectile(p, 4)
	end,
	[9] = function(p)
		MapRifts.spinProjectile(p)
	end,
	[12] = function(p)
		MapRifts.runProjectile(p, 3)
		MapRifts.runProjectile(p, 4)
	end,
	[16] = function(p)
		MapRifts.runProjectile(p, 5)
		MapRifts.runProjectile(p, 6)
	end,
	[19] = function(p)
		MapRifts.runProjectile(p, 7)
	end
}

function MapRifts.cleanup(p)
	MapRifts.init(p)
end

return MapRifts