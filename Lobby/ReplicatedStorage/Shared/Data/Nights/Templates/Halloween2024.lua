local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local parent = script.Parent.Parent
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Types = require(parent.Types)
require(parent.Timezone)

local isClient = RunService:IsClient()
local Shaker

if isClient then
	Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
else
	Shaker = nil
end

return Types({
	name = "Halloween2024",
	startsAt = DateTime.fromUniversalTime(2024, 1, 1),
	endsAt = DateTime.fromUniversalTime(2024, 12, 25),
	nights = {
		{
			map = "Failed Gateway",
			startsAt = DateTime.fromUniversalTime(2024, 10, 23, 19)
		},
		{
			map = "The Nightmare Realm",
			startsAt = DateTime.fromUniversalTime(2024, 10, 25, 19)
		},
		{
			map = "Containment",
			startsAt = DateTime.fromUniversalTime(2024, 10, 30, 19)
		}
	},
	init = function(player)
		player.Character.Parent = nil
		player.Model.Statue.Transparency = 0
		player.Model.Statue.CanCollide = true
		player.Interaction.Enabled = false
	end,
	intro = function(p)
		local tweenInfo = TweenInfo.new(2)

		TweenService:Create(p.Model.Lock.Tombstone, tweenInfo, {
			Position = p.Model.Lock.Tombstone.Position - Vector3.new(0, 6, 0)
		}):Play()

		TweenService:Create(p.Model.Lock.Lock, tweenInfo, {
			Position = p.Model.Lock.Lock.Position - Vector3.new(0, 6, 0)
		}):Play()

		p.Model.Lock.Tombstone.Shift:Play()
		p.Model.Lock.Tombstone.Dirt.Enabled = true

		local statue = p.Model.Statue
		local neonColor = statue:GetAttribute("NeonColor") or Color3.fromRGB(242, 197, 234)

		statue.Material = Enum.Material.Neon
		statue.Color = neonColor:Lerp(Color3.new(0, 0, 0), 0.9)

		local vector3 = Vector3.new(statue.Size.X * 1.1, statue.Size.Y * 1.1, statue.Size.Z * 1.1)

		local cframe2 = statue.CFrame + Vector3.new(0, statue.Size.Y * 1.1 - statue.Size.Y, 0)

		for _, emitter in pairs(p.Model.Active:GetDescendants()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = true
			end
		end

		local color = statue.Color
		local cframe = statue.CFrame
		local size = statue.Size

		local total = 0

		local steppedConnection = RunService.Stepped:Connect(function(_, dt)
			local v = math.clamp(total / 3.5, 0, 1)
			total += dt

			for _, emitter in pairs(p.Model.Active:GetDescendants()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Rate = math.round(v * 50) + 25
				end
			end

			statue.Color = color:Lerp(neonColor, v)
			statue.Size = size:Lerp(vector3, v)
			statue.CFrame = cframe:Lerp(cframe2, v) * CFrame.new(
				math.random(-1, 1) * 0.1 + v * 0.3,
				math.random(-1, 1) * 0.1 + v * 0.3,
				math.random(-1, 1) * 0.1 + v * 0.3
			)
		end)

		statue.Riser:Play()
		task.wait(3.5)

		steppedConnection:Disconnect()
		statue.CFrame = cframe2
	end,
	unlock = function(player)
		local statue = player.Model.Statue
		statue.Transparency = 1
		statue.CanCollide = false

		EmitterManager.manualEmit(player.Model.Explosion)
		player.Model.Lock:Destroy()

		player.Character.Parent = player.Model
		player.Interaction.Enabled = true

		for _, emitter in pairs(player.Model.Active:GetDescendants()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Rate = 0
			end
		end

		if isClient then
			Shaker:Shake({ 5, 10, 0, 1.5 }, 0.5, 1, {
				position = player.Model.WorldPivot.Position,
				radius = 100
			})
		end
	end,
	countDown = function(p, p2: number)
		local lock = p.Model:FindFirstChild("Lock")
		local counter = lock and lock:FindFirstChild("Counter", true)

		if not counter then
			return
		end

		counter.Text = `Days: {math.floor(p2 / 86400)}, Hours: {math.floor(p2 / 3600 % 24)}\nMinutes: {math.floor(p2 / 60 % 60)}, Seconds: {math.floor(p2 % 60)}`
	end
})