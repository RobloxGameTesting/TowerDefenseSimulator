local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Maid = require(ReplicatedStorage.Shared.Modules.GuiLib.Utilities.Maid)
local DebugLineGraph = {}
DebugLineGraph.__index = DebugLineGraph

local color = Color3.fromRGB(113, 221, 109)
local color2 = Color3.fromRGB(255, 255, 255)

local frame = Instance.new("Frame")
frame.Visible = true
frame.BackgroundTransparency = 1
frame.AnchorPoint = Vector2.new(1, 0)
frame.Size = UDim2.new(0, 200, 0, 200)

local dotContainer = Instance.new("Frame")
dotContainer.BackgroundTransparency = 1
dotContainer.AnchorPoint = Vector2.new(0.5, 0.5)
dotContainer.Size = UDim2.new(0.9, 0, 0.9, 0)
dotContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
dotContainer.Name = "DotContainer"
dotContainer.Parent = frame

local frame2 = Instance.new("Frame")
frame2.BackgroundColor3 = color2
frame2.BorderSizePixel = 0
frame2.ZIndex = 2
frame2.Parent = frame
frame2.AnchorPoint = Vector2.new(0, 0)
frame2.Size = UDim2.new(1, 0, 0, 1)
frame2.Position = UDim2.new(0, 0, 1, 0)

local frame3 = Instance.new("Frame")
frame3.BackgroundColor3 = color2
frame3.BorderSizePixel = 0
frame3.ZIndex = 2
frame3.Parent = frame
frame3.AnchorPoint = Vector2.new(1, 0)
frame3.Size = UDim2.new(0, 1, 1, 0)
frame3.Position = UDim2.new(0, 0, 0, 0)

local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
uiAspectRatioConstraint.AspectRatio = 1.5
uiAspectRatioConstraint.Parent = frame

local title = Instance.new("TextLabel")
title.Font = Enum.Font.Gotham
title.Size = UDim2.new(0, 0, 0, 0)
title.Position = UDim2.new(0, 5, 1, 0)
title.AnchorPoint = Vector2.new(0, 1)
title.BackgroundTransparency = 1
title.TextColor3 = color2
title.TextXAlignment = Enum.TextXAlignment.Right
title.AutomaticSize = Enum.AutomaticSize.XY
title.TextSize = 12
title.Name = "Title"
title.Text = ""
title.Parent = frame

local min = Instance.new("TextLabel")
min.Font = Enum.Font.Gotham
min.Size = UDim2.new(0, 0, 0, 0)
min.Position = UDim2.new(-0.05, 0, 1, 0)
min.AnchorPoint = Vector2.new(1, 0.5)
min.BackgroundTransparency = 1
min.TextColor3 = color2
min.TextXAlignment = Enum.TextXAlignment.Right
min.AutomaticSize = Enum.AutomaticSize.XY
min.TextSize = 12
min.Name = "Min"
min.Text = ""
min.Parent = frame

local max = Instance.new("TextLabel")
max.Font = Enum.Font.Gotham
max.Size = UDim2.new(0, 0, 0, 0)
max.Position = UDim2.new(-0.05, 0, 0, 0)
max.AnchorPoint = Vector2.new(1, 0.5)
max.BackgroundTransparency = 1
max.TextColor3 = color2
max.TextXAlignment = Enum.TextXAlignment.Right
max.AutomaticSize = Enum.AutomaticSize.XY
max.TextSize = 12
max.Name = "Max"
max.Text = ""
max.Parent = frame

local frame4 = Instance.new("Frame")
frame4.BackgroundColor3 = color2
frame4.BackgroundTransparency = 0.7
frame4.BorderSizePixel = 0
frame4.ZIndex = 0
frame4.AnchorPoint = Vector2.new(0.5, 0.5)
frame4.Size = UDim2.new(1, 0, 0, 1)
frame4.Position = UDim2.new(0.5, 0, 0, 0)
frame4.Parent = dotContainer

local stats = Instance.new("TextLabel")
stats.Font = Enum.Font.Gotham
stats.Size = UDim2.new(0, 0, 0, 0)
stats.AnchorPoint = Vector2.new(1, 0.5)
stats.BackgroundTransparency = 1
stats.TextColor3 = color2
stats.TextXAlignment = Enum.TextXAlignment.Right
stats.AutomaticSize = Enum.AutomaticSize.XY
stats.TextSize = 12
stats.Name = "Stats"
stats.Text = ""

local mouse = Players.LocalPlayer:GetMouse()

function DebugLineGraph.new(parent, text: string, value: number?)
	local object = setmetatable({}, DebugLineGraph)

	local v = value or 3

	object.UI = frame:Clone()
	object.UI.Title.Text = text

	object._midpoints = {}

	for i = 1, v do
		local v2 = i / (v + 0.5)

		local mid = Instance.new("TextLabel")
		mid.Font = Enum.Font.Gotham
		mid.Size = UDim2.new(0, 0, 0, 0)
		mid.Position = UDim2.new(-0.1, 0, v2, 0)
		mid.AnchorPoint = Vector2.new(1, 0.5)
		mid.TextTransparency = 0.5
		mid.BackgroundTransparency = 1
		mid.TextColor3 = color2
		mid.TextXAlignment = Enum.TextXAlignment.Right
		mid.AutomaticSize = Enum.AutomaticSize.XY
		mid.TextSize = 12
		mid.Name = "Mid"
		mid.Text = ""
		mid.Parent = object.UI.DotContainer

		local frame5 = Instance.new("Frame")
		frame5.BackgroundColor3 = color2
		frame5.BackgroundTransparency = 0.7
		frame5.BorderSizePixel = 0
		frame5.ZIndex = 0
		frame5.AnchorPoint = Vector2.new(0.5, 0.5)
		frame5.Size = UDim2.new(1, 0, 0, 1)
		frame5.Position = UDim2.new(0.5, 0, v2, 0)
		frame5.Parent = object.UI.DotContainer

		table.insert(object._midpoints, { mid, v2 })
	end

	object._maid = Maid.new()
	object._dots = {}

	RunService.Heartbeat:Connect(function()
		local vector2 = Vector2.new(mouse.X, mouse.Y)

		for _, dot in object._dots do
			if (vector2 - dot.AbsolutePosition).Magnitude < 9 then
				dot.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
				dot.Stats.Visible = true
			else
				dot.BackgroundColor3 = color
				dot.Stats.Visible = false
			end
		end
	end)

	object.UI.Parent = parent

	return object
end

function DebugLineGraph:Draw(list)
	self._maid:Sweep()

	self._maid:Mark(function()
		self._dots = {}
	end)

	local v = not next(list) and 0 or math.max(unpack(list))
	local count = #list

	self.UI.Min.Text = 0
	self.UI.Max.Text = Comma((tostring(v)))

	local dotContainer2 = self.UI.DotContainer
	local v2 = nil

	for _, midpoint in ipairs(self._midpoints) do
		midpoint[1].Text = Comma((tostring((math.floor(v * (1 - midpoint[2]))))))
	end

	for i = 1, count do
		local item = list[i]
		local v3 = 1 - item / v

		local frame5 = Instance.new("Frame")
		frame5.BackgroundColor3 = color
		frame5.BorderSizePixel = 0
		frame5.ZIndex = 2
		frame5.Parent = dotContainer2
		frame5.AnchorPoint = Vector2.new(0.5, 0.5)
		frame5.Size = UDim2.new(0, 2, 0, 2)
		frame5.Position = UDim2.new((i - 1) / (count - 1), 0, v3, 0)

		local stats2 = Instance.new("TextLabel")
		stats2.Font = Enum.Font.GothamBold
		stats2.Size = UDim2.new(0, 0, 0, 0)
		stats2.AnchorPoint = Vector2.new(0.5, 1)
		stats2.BackgroundTransparency = 1
		stats2.TextColor3 = color2
		stats2.TextXAlignment = Enum.TextXAlignment.Center
		stats2.AutomaticSize = Enum.AutomaticSize.XY
		stats2.TextSize = 12
		stats2.Name = "Stats"
		stats2.Text = Comma((tostring(item))) .. "\n" .. Comma((tostring(i)))
		stats2.Visible = false
		stats2.Parent = frame5

		table.insert(self._dots, frame5)

		if v2 then
			local absolutePosition = v2.AbsolutePosition
			local absolutePosition2 = frame5.AbsolutePosition

			local v4 = absolutePosition2 - absolutePosition
			local v5 = math.sqrt(v4.X ^ 2 + v4.Y ^ 2)
			local vector2 = Vector2.new(
				(absolutePosition2.X + absolutePosition.X) / 2,
				(absolutePosition2.Y + absolutePosition.Y) / 2
			)
			local vector2_2 = Vector2.new(
				(vector2.X - dotContainer2.AbsolutePosition.X) / dotContainer2.AbsoluteSize.X,
				(vector2.Y - dotContainer2.AbsolutePosition.Y) / dotContainer2.AbsoluteSize.Y
			)

			local frame6 = Instance.new("Frame")
			frame6.BackgroundTransparency = 0.5
			frame6.BackgroundColor3 = color
			frame6.BorderSizePixel = 0
			frame6.ZIndex = 1
			frame6.AnchorPoint = Vector2.new(0.5, 0.5)
			frame6.Size = UDim2.new(0, v5, 0, 1)
			frame6.Rotation = math.deg((math.atan2(v4.Y, v4.X)))
			frame6.Position = UDim2.new(vector2_2.X, 0, vector2_2.Y, 2)
			frame6.Parent = dotContainer2

			self._maid:Mark(frame6)
		end

		self._maid:Mark(frame5)
		v2 = frame5
	end
end

return DebugLineGraph