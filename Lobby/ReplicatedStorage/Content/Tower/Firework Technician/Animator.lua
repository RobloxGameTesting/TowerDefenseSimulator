local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

local function Rocket(p, position)
	local fireworkRockets = ReplicatedStorage.Assets.Effects.Client.FireworkRockets

	local renderSteppedConnection = nil
	local total = 0

	local clone = fireworkRockets:GetChildren()[math.random(1, #fireworkRockets:GetChildren())]:Clone()
	clone.Parent = workspace

	local number = Random.new():NextNumber(0.2, 0.3)

	local v = CFrame.new()
	local RunService2 = game:GetService("RunService")
	renderSteppedConnection = RunService2.RenderStepped:Connect(function(dt)
		total += dt * GameState.TimeScale / number

		if clone and clone.Parent and not (total >= 1) then
			local cframe = CFrame.new(math.noise(total * number) * 8, math.noise(total * number) * 10, 0)
			local lerped = p:Lerp(position, total)
			local v2 = CFrame.new(lerped) * cframe
			local v3 = (v.Position - v2.Position).Unit * 2

			clone:PivotTo(CFrame.new(v2.Position, v2.Position - v3) * CFrame.Angles(-1.5707963267948966, 0, 0))

			v = v2
		else
			if clone and clone.Parent then
				local v2 = { "Red", "Yellow", "Blue" }

				EmitterManager.Emit(`{v2[math.random(1, #v2)]}Firework`, CFrame.new(position), 2)

				for _, descendant in pairs(clone:GetDescendants()) do
					if descendant:IsA("BasePart") then
						descendant.Transparency = 1
					elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
						descendant.Enabled = false
					end
				end

				Debris:AddItem(clone, 2)
			end

			renderSteppedConnection:Disconnect()
		end
	end)
end

function Animator:_playAnimation(p: string, value: number)
	return self:Animate(p, nil, { value or 0.1 })
end

function Animator:_updateTransparency(transparency: number)
	for _, folder in self.Model.Weapon:GetChildren() do
		if math.clamp(tonumber(folder.Name:match("%d+")), 0, 2) > self:GetLevel() then
			continue
		end

		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") then
				part.Transparency = transparency
			end
		end
	end
end

function Animator:Initialize()
	local v = Maid.new()
	self.Maid:Mark(v)

	local v2 = {
		Thunk = function()
			EasySound.Play({
				id = self.Model.HumanoidRootPart.Thunk.SoundId,
				parent = self.Model.HumanoidRootPart,
				audioGroup = "Towers",
				playbackSpeed = Random.new():NextNumber(0.9, 1.1),
				destroyOnEnd = true
			})
		end,
		Transparency = function(p)
			self:_updateTransparency(p)
		end,
		Fire = function(p)
			local v2 = self.Model.Weapon[`Firework{p}`]
			v2.FuseVFX.Value.ParticleEmitter.Enabled = false

			local folder = v2:Clone()
			folder.Base["1"].Glow.Enabled = true

			if folder:IsA("Folder") then
				local parent = Create("Model", { Name = folder.Name, PrimaryPart = folder.Base })

				for _, child in folder:GetChildren() do
					child.Parent = parent
				end

				folder = parent
			end

			EasySound.Play({
				id = self.Model.HumanoidRootPart.Whistle.SoundId,
				parent = folder.Fuse,
				audioGroup = "Towers",
				playbackSpeed = Random.new():NextNumber(0.98, 1.05),
				destroyOnEnd = true
			})

			for _, descendant in folder:GetDescendants() do
				if descendant:IsA("BasePart") then
					descendant.Transparency = 0
					descendant.Anchored = true
				end

				if descendant:IsA("WeldConstraint") or descendant:IsA("Motor6D") then
					descendant:Destroy()
				end
			end

			folder.Parent = workspace

			local v3 = self:GetLevel() < 4 and "Launch" or "MaxLaunch"
			EasySound.Play({
				id = self.Model.HumanoidRootPart[v3].SoundId,
				parent = folder.Fuse,
				audioGroup = "Towers",
				destroyOnEnd = true
			})

			local value = v2.Spawn.Value
			local position = self.FBXModel and value.WorldCFrame.Position or value.CFrame.Position

			local v4 = position + Vector3.new(math.random(-4, 4), Random.new():NextNumber(12, 14), math.random(-4, 4))

			folder:PivotTo(CFrame.new(position))

			if self:GetLevel() < 4 then
				TimescaleUtilities.Wait(0.5)
			else
				EmitterManager.manualEmit(self.Model.Effect)
			end

			local total = 0
			local heartbeatConnection = nil

			local v5 = CFrame.new()
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				local v6 = dt * GameState.TimeScale
				total += v6 / 0.3

				if total >= 1 then
					heartbeatConnection:Disconnect()

					for _, part in folder:GetDescendants() do
						if part:IsA("BasePart") then
							part.Transparency = 1
						end
					end

					EmitterManager.manualEmit(folder.Base.Explosion)

					EasySound.Play({
						id = self.Model.HumanoidRootPart.Explosion.SoundId,
						parent = folder.Fuse,
						audioGroup = "Towers",
						playbackSpeed = Random.new():NextNumber(0.9, 1.1),
						destroyOnEnd = true
					})

					TimescaleUtilities.CleanUp(folder, 4)
				else
					local cframe = CFrame.new(math.noise(total * 0.3) * 2, 0, math.noise(total * 0.3) * 2)
					local lerped = position:Lerp(v4, total)
					local v7 = CFrame.new(lerped) * cframe
					local v8 = (v5.Position - v7.Position).Unit * 2

					folder.Base.CFrame = CFrame.new(v7.Position, v7.Position - v8) * CFrame.Angles(-1.5707963267948966, 0, 0)

					v5 = v7
				end
			end)
		end,
		Light = function(p)
			EasySound.Play({
				id = self.Model.HumanoidRootPart.LightUp.SoundId,
				parent = self.Model.Weapon[`Firework{p}`].Fuse,
				audioGroup = "Towers",
				playbackSpeed = Random.new():NextNumber(0.9, 1.1),
				destroyOnEnd = true
			})

			self.Model.Weapon[`Firework{p}`].FuseVFX.Value.ParticleEmitter.Enabled = true
		end
	}

	self.Executables = {
		Fireworks = function()
			v:Sweep()

			local v3 = self:_playAnimation("Fire")

			for k, v4 in v2 do
				v:Mark(v3:GetMarkerReachedSignal(k):Connect(v4))
			end

			v:Mark(v3.Ended:Connect(function()
				self:_playAnimation("Cheer")
			end))
		end,
		FireworkTrail = function(p, p2)
			Rocket(p, p2)
		end
	}

	self.OnUpgrade:Connect(function()
		self:_updateTransparency(0)
	end)

	self:_updateTransparency(0)
end

return Animator