local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local parent = script.Parent.Parent

local Timezone = require(ReplicatedStorage.Shared.Data.Events.Timezone)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Types = require(parent.Types)
local Shaker

if RunService:IsClient() then
	Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
else
	Shaker = nil
end

local function getTime(dateTime) -- 2 equivalent calls inferred from this helper
	return Timezone("EST")(dateTime)
end

return Types({
	name = "Christmas2025",
	startsAt = getTime(DateTime.fromUniversalTime(2025, 12, 19, 20, 30)), -- inferred equivalent call
	endsAt = Timezone("EST")(DateTime.fromUniversalTime(2026, 1, 28, 16, 0)),
	nights = {
		{
			map = "The Narratorium",
			startsAt = getTime(DateTime.fromUniversalTime(2025, 12, 19, 20, 30)) -- inferred equivalent call
		}
	},
	init = function(self)
		local positionsByLabel = {}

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

					label.Position = positionsByLabel[label] + UDim2.fromScale(
						0,
						math.sin(tick() + frame.LayoutOrder) / 10
					)
					label.Rotation = math.cos(tick() + frame.LayoutOrder) * 5
				end
			end
		end)

		self.lastDay = -1
		self.lastHour = -1
		self.lastMinute = -1
		self.lastSecond = -1

		local nights = Players.LocalPlayer:WaitForChild("Nights")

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
			for _, frame in surfaceGui.Frame:GetChildren() do
				if frame.Name == "LIVE_TEXT" then
					frame.Visible = self._active
				elseif frame:IsA("Frame") and frame.Name ~= "EventLabelTemplate" then
					if self._active then
						frame.Visible = false
					else
						frame.Visible = true
					end
				end
			end

			surfaceGui.Frame.UIListLayout.Padding = UDim.new(0, 12)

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
	end,
	intro = function(_) end,
	unlock = function(p)
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://93039252123020"
		sound.Parent = workspace
		sound.Volume = 1.2

		if not sound.IsLoaded then
			sound.Loaded:Wait()
		end

		sound:Play()

		task.wait(1)

		local Animation = require(p.Model.TicketMachine.Animation)
		Animation().Event:Connect(function()
			Shaker:Shake({ 1, 10, 0.01, 1 }, 0.2, 0.5)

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
			p.Model.TeleportorToMainArea.CanTouch = true
		end)
	end,
	countDown = function(self, p: number)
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
})