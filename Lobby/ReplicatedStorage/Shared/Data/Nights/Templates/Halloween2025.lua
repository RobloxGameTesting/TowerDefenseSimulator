local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local parent = script.Parent.Parent
local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local Timezone = require(ReplicatedStorage.Shared.Data.Events.Timezone)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Types = require(parent.Types)
local Shaker

if RunService:IsClient() then
	Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
else
	Shaker = nil
end

local function gateAnimation(model)
	local pivot = model.LeftDoor:GetPivot()
	local pivot2 = model.RightDoor:GetPivot()

	local numberValue = Instance.new("NumberValue")
	local numberValue2 = Instance.new("NumberValue")

	local key = model.Key
	local lock = model.Lock
	local numberValue3 = Instance.new("NumberValue")

	local numberValue4 = Instance.new("NumberValue")

	for _, trail in key:GetDescendants() do
		if trail:IsA("Trail") then
			trail.Enabled = false
		end
	end

	local thread = task.spawn(function()
		model.Sounds.DoorOpen:Play()

		task.delay(0.01, function()
			for _, trail in key:GetDescendants() do
				if trail:IsA("Trail") then
					trail.Enabled = true
				end
			end
		end)

		local v = {
			key.CFrame * CFrame.new(0, 12, -5.7) * CFrame.Angles(1.2217304763960306, 0, 1.5707963267948966),
			key.CFrame * CFrame.new(0, 6, -14) * CFrame.Angles(1.2217304763960306, 0, 0),
			key.CFrame * CFrame.new(0, -2, -10) * CFrame.Angles(-0.3490658503988659, 0, -3.141592653589793),
			key.CFrame * CFrame.new(0, -1, -4) * CFrame.Angles(-0.3490658503988659, 0, 6.283185307179586),
			key.CFrame * CFrame.new(0, 0, 0.1) * CFrame.Angles(0.03490658503988659, 0, 6.283185307179586),
			key.CFrame * CFrame.new(0, 0, 2),
			key.CFrame * CFrame.new(0, 0, 3.6),
			key.CFrame * CFrame.new(0, 0, 3.63)
		}

		TweenService:Create(key, TweenInfo.new(0.85), { Transparency = 0 }):Play()

		local v2 = CatRom.new(v)

		TweenService:Create(numberValue3, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Value = 0.93
		}):Play()

		task.delay(1.9, function()
			for _, trail in key:GetDescendants() do
				if trail:IsA("Trail") then
					trail.Enabled = false
				end
			end
		end)

		task.delay(2.1, function()
			TweenService:Create(numberValue3, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Value = 0.9
			}):Play()
			task.wait(0.4)

			TweenService:Create(numberValue3, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Value = 1
			}):Play()

			task.wait(0.13)

			TweenService:Create(model.Light.PointLight, TweenInfo.new(0.1), { Brightness = 6 }):Play()
			task.delay(0.1, function()
				TweenService:Create(
					model.Light.PointLight,
					TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = 0 }
				):Play()
			end)

			EmitterManager.manualEmit(model.Sparkles)
		end)

		local flag = false

		task.delay(3, function()
			TweenService:Create(numberValue4, TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
				Value = 30
			}):Play()
			task.wait(0.1)
			TweenService:Create(numberValue4, TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
				Value = 20
			}):Play()
			TweenService:Create(numberValue4, TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
				Value = 30
			}):Play()
			task.wait(0.1)
			TweenService:Create(numberValue4, TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
				Value = 20
			}):Play()
			task.wait(0.1)
			TweenService:Create(numberValue4, TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
				Value = 30
			}):Play()
			task.wait(0.1)
			TweenService:Create(numberValue4, TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
				Value = 20
			}):Play()
			task.wait(0.6)
			TweenService:Create(numberValue4, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Value = 90
			}):Play()
			task.wait(0.23)
			flag = true

			for _, descendant in model.Portal:GetDescendants() do
				pcall(function()
					descendant.Enabled = true
				end)
			end

			EmitterManager.manualEmit(model.Portal.RotPart3)

			TweenService:Create(model.Light2.PointLight, TweenInfo.new(0.1), { Brightness = 6 }):Play()
			task.delay(0.1, function()
				TweenService:Create(
					model.Light2.PointLight,
					TweenInfo.new(5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = 0 }
				):Play()
			end)

			TweenService:Create(numberValue, TweenInfo.new(2, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
				Value = 105
			}):Play()
			task.delay(0.01, function()
				TweenService:Create(
					numberValue2,
					TweenInfo.new(2.8, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
					{ Value = 123 }
				):Play()
			end)

			local v3 = key
			local v4 = lock

			local clone = v3:Clone()
			local clone2 = v4:Clone()
			clone.Parent = v3.Parent
			clone2.Parent = v4.Parent
			v3:Destroy()
			v4:Destroy()

			clone.Anchored = false
			clone2.Anchored = false

			task.defer(function()
				clone2.CanCollide = true
			end)

			clone2:ApplyImpulse(clone.CFrame.LookVector * 60 + Vector3.new(0, 20, 0))
			clone:ApplyImpulse(clone.CFrame.LookVector * 60 + Vector3.new(0, 20, 0))
			clone:ApplyAngularImpulse(clone.CFrame.LookVector * -10)

			Shaker:Shake({ 1, 10, 0.01, 1 }, 0.2, 0.5)

			model.Portal.PartEffect.Linked:SetAttribute("Disabled", false)

			TweenService:Create(Lighting, TweenInfo.new(0.02, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				ExposureCompensation = 3
			}):Play()

			task.delay(0.02, function()
				TweenService:Create(
					Lighting,
					TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ ExposureCompensation = 0 }
				):Play()
			end)

			model.Sounds.Hum.Volume = 0.01
			model.Sounds.Hum.PlaybackSpeed = 0
			TweenService:Create(model.Sounds.Hum, TweenInfo.new(4, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				PlaybackSpeed = 1,
				Volume = 0.16
			}):Play()
			model.Sounds.Hum:Play()

			task.delay(0.5, function()
				TweenService:Create(clone2, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					Transparency = 1
				}):Play()
				TweenService:Create(clone, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					Transparency = 1
				}):Play()
			end)
		end)

		local function u()
			model.LeftDoor:PivotTo(pivot * CFrame.Angles(0, 0, -math.rad(numberValue.Value)))

			model.RightDoor:PivotTo(pivot2 * CFrame.Angles(0, 0, (math.rad(numberValue2.Value))))

			if flag then
				return
			end

			key.CFrame = v2:SolveRotCFrame(numberValue3.Value) * CFrame.Angles(0, 0, (math.rad(numberValue4.Value)))
		end

		u()
		numberValue3.Changed:Connect(u)
		numberValue4.Changed:Connect(u)
		numberValue.Changed:Connect(u)
		numberValue2.Changed:Connect(u)
	end)

	return function()
		numberValue:Destroy()
		numberValue2:Destroy()
		numberValue3:Destroy()
		numberValue4:Destroy()
		model:Destroy()
		task.cancel(thread)
	end
end

local function removeSection(folder)
	local v = {}

	local v2 = Maid.new()
	v2:Mark(folder.DescendantAdded:Connect(function(instance)
		if instance:IsA("SurfaceGui") then
			v[instance] = { instance.Enabled }
			instance.Enabled = false
		end

		if instance:IsA("BasePart") and instance.Parent.Name ~= "Character" then
			v[instance] = { instance.Transparency, instance.CanCollide, instance.CFrame }

			instance.Transparency = 1
			instance.CanCollide = false
			instance.CFrame += Vector3.new(0, Random.new():NextNumber(-50, -70), 0)
		end

		if instance:IsA("ParticleEmitter") then
			v[instance] = { instance.Enabled }
			instance.Enabled = false
		end

		if instance:IsA("Light") then
			v[instance] = { instance.Enabled }
			instance.Enabled = false
		end
	end))

	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("SurfaceGui") then
			v[descendant] = { descendant.Enabled }
			descendant.Enabled = false
		end

		if descendant:IsA("BasePart") and descendant.Parent.Name == "Character" then
			v[descendant] = { descendant.Transparency, descendant.CanCollide, descendant.CFrame }
			descendant.Transparency = 1
		end

		if descendant:IsA("BasePart") and descendant.Parent.Name ~= "Character" then
			v[descendant] = { descendant.Transparency, descendant.CanCollide, descendant.CFrame }

			descendant.Transparency = 1
			descendant.CanCollide = false
			descendant.CFrame += Vector3.new(0, Random.new():NextNumber(-50, -70), 0)
		end

		if descendant:IsA("ParticleEmitter") then
			v[descendant] = { descendant.Enabled }
			descendant.Enabled = false
		end

		if not descendant:IsA("Light") then
			continue
		end

		v[descendant] = { descendant.Enabled }
		descendant.Enabled = false
	end

	return function()
		v2:Sweep()

		for instance, v3 in v do
			if instance:IsA("SurfaceGui") then
				task.delay(1, function()
					instance.Enabled = v3[1]
				end)
			end

			if instance:IsA("BasePart") then
				task.delay(Random.new():NextNumber(0.01, 0.1), function()
					TweenService:Create(
						instance,
						TweenInfo.new(6, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
						{ CFrame = v3[3] }
					):Play()

					TweenService:Create(instance, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
						Transparency = v3[1],
						CanCollide = v3[2]
					}):Play()
				end)
			elseif instance:IsA("ParticleEmitter") or instance:IsA("Light") then
				task.delay(1, function()
					instance.Enabled = v3[1]
				end)
			end
		end
	end
end

local function getTime(p)
	if not SharedGameConstants.IS_PROD then
		p = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)
	end

	return Timezone("EST")(p)
end

local dateTime = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)

if not SharedGameConstants.IS_PROD then
	dateTime = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)
end

local v = {
	name = "Halloween2025",
	startsAt = Timezone("EST")(dateTime),
	endsAt = Timezone("EST")(DateTime.fromUniversalTime(2025, 11, 26, 15, 0)),
	nights = 0,
	init = 0,
	intro = 0,
	unlock = 0,
	countDown = 0
}

local dateTime2 = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)

if not SharedGameConstants.IS_PROD then
	dateTime2 = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)
end

local v2 = { map = "Outpost 16", startsAt = Timezone("EST")(dateTime2) }

local dateTime3 = DateTime.fromUniversalTime(2025, 10, 25, 17, 0)

if not SharedGameConstants.IS_PROD then
	dateTime3 = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)
end

local nights2 = {
	v2,
	{ map = "Banlands", startsAt = Timezone("EST")(dateTime3) },
	nil
}

local dateTime4 = DateTime.fromUniversalTime(2025, 10, 31, 20, 0)

if not SharedGameConstants.IS_PROD then
	dateTime4 = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)
end

nights2[3] = { map = "Blind Faith", startsAt = Timezone("EST")(dateTime4) }
v.nights = nights2

function v:init()
	self._unlock = removeSection(self.Model.Parent[`Night{self.Night}Area`])

	local model = self.Model
	local positionsByLabel = {}

	for _, descendant in model.Portal:GetDescendants() do
		if not descendant:IsDescendantOf(model.Portal.RotPart3) then
			pcall(function()
				descendant.Enabled = false
			end)
		end
	end

	local surfaceGui = self.Model.Timer.SurfaceGui
	RunService.Heartbeat:Connect(function(_)
		for _, frame in surfaceGui.Frame:GetChildren() do
			if not frame:IsA("Frame") then
				continue
			end

			for _, label in frame:GetChildren() do
				if not label:IsA("TextLabel") then
					continue
				end

				if not positionsByLabel[label] then
					positionsByLabel[label] = label.Position
				end

				label.Position = positionsByLabel[label] + UDim2.fromScale(0, math.sin(tick() + frame.LayoutOrder) / 10)
				label.Rotation = math.cos(tick() + frame.LayoutOrder) * 5
			end
		end
	end)

	self.lastDay = -1
	self.lastHour = -1
	self.lastMinute = -1
	self.lastSecond = -1

	local nights = Players.LocalPlayer:WaitForChild("Nights")

	local v3 = "PLAY NIGHT " .. tostring(self.Night - 1) .. " TO UNLOCK"

	for i = 1, string.len(v3) do
		local text = string.sub(v3, i, i)
		local clone = ReplicatedStorage.EventLabelTemplate:Clone()

		for _, label in clone:GetChildren() do
			if label:IsA("TextLabel") then
				label.Text = text
			end
		end

		clone.Parent = surfaceGui.Frame
		clone.LayoutOrder = i
		clone.Visible = false
	end

	for i = 1, 4 do
		local text = string.sub("LIVE", i, i)
		local LIVE_TEXT = ReplicatedStorage.EventLabelTemplate2:Clone()
		LIVE_TEXT.Name = "LIVE_TEXT"

		for _, label in LIVE_TEXT:GetChildren() do
			if label:IsA("TextLabel") then
				label.Text = text
			end
		end

		LIVE_TEXT.Parent = surfaceGui.Frame
		LIVE_TEXT.LayoutOrder = i
		LIVE_TEXT.Visible = false
	end

	function self:_updateTimer(value: string, p: number)
		local v4 = self.Night > (nights:GetAttribute("Halloween2025") or 1)

		model.Locked.SurfaceGui.Enabled = v4

		for _, frame in surfaceGui.Frame:GetChildren() do
			if frame.Name == "LIVE_TEXT" then
				frame.Visible = self._active and not v4
			elseif frame:IsA("Frame") and frame.Name ~= "EventLabelTemplate" then
				if p == 0 and not string.find(frame.Name:lower(), "seconds") or self._active then
					frame.Visible = false
				else
					frame.Visible = not v4
				end
			elseif frame.Name == "EventLabelTemplate" then
				frame.Visible = v4
			end
		end

		surfaceGui.Frame.UIListLayout.Padding = UDim.new(0, v4 and 0 or 12)

		local child = surfaceGui.Frame:FindFirstChild(value or "")

		if child then
			for _, label in child:GetChildren() do
				if not label:IsA("TextLabel") then
					continue
				end

				label.Text = string.format("%02d", p)

				if not label:FindFirstChild("UIScale") then
					continue
				end

				if label.Name == "GradientText" then
					TweenService:Create(
						label.UIGradient,
						TweenInfo.new(0.98, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ Offset = Vector2.new(1, 0) }
					):Play()
					task.delay(0.981, function()
						label.UIGradient.Offset = Vector2.new(-1, 0)
					end)
				end

				spr.target(label.UIScale, 0.65, 4, { Scale = 1.2 })
				task.delay(0.1, function()
					spr.target(label.UIScale, 0.65, 2, { Scale = 1 })
				end)
			end
		end
	end

	nights.AttributeChanged:Connect(function()
		self:_updateTimer()
	end)
end

function v.intro(_) end

function v:unlock()
	local model = self.Model

	self._unlock()

	gateAnimation(model)
end

function v:countDown(p: number)
	local lastDay = math.floor(p / 86400)
	local lastHour = math.floor(p % 86400 / 3600)
	local lastMinute = math.floor(p % 3600 / 60)
	local lastSecond = math.floor(p % 60)

	self._active = p <= 0 and not self.ended

	if lastDay ~= self.lastDay then
		self.lastDay = lastDay
		self:_updateTimer("Days", lastDay)
	end

	if lastHour ~= self.lastHour then
		self.lastHour = lastHour
		self:_updateTimer("Hours", lastHour)
	end

	if lastMinute ~= self.lastMinute then
		self.lastMinute = lastMinute
		self:_updateTimer("Minutes", lastMinute)
	end

	if lastSecond ~= self.lastSecond then
		self.lastSecond = lastSecond
		self:_updateTimer("Seconds", lastSecond)
	end
end

return Types(v)