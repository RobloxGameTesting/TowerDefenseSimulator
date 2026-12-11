local StatisticsBarChartUI = {}
StatisticsBarChartUI.__index = StatisticsBarChartUI

local color = Color3.fromRGB(255, 79, 79)

local color2 = Color3.fromRGB(113, 221, 109)
local color3 = Color3.fromRGB(255, 255, 255)

local frame = Instance.new("Frame")
frame.Visible = false
frame.BackgroundTransparency = 1
frame.AnchorPoint = Vector2.new(1, 0)
frame.Size = UDim2.new(0.3, 0, 0.3, 0)

local frame2 = Instance.new("Frame")
frame2.BackgroundColor3 = color3
frame2.BorderSizePixel = 0
frame2.ZIndex = 2
frame2.Parent = frame
frame2.AnchorPoint = Vector2.new(0, 0)
frame2.Size = UDim2.new(1, 0, 0, 1)
frame2.Position = UDim2.new(0, 0, 1, 0)

local frame3 = Instance.new("Frame")
frame3.BackgroundColor3 = color3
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
title.AnchorPoint = Vector2.new(0, 1)
title.BackgroundTransparency = 1
title.TextColor3 = color3
title.TextXAlignment = Enum.TextXAlignment.Right
title.AutomaticSize = Enum.AutomaticSize.XY
title.TextSize = 12
title.Name = "Title"
title.Text = ""
title.Parent = frame

local stats = Instance.new("TextLabel")
stats.Font = Enum.Font.Gotham
stats.Size = UDim2.new(0, 0, 0, 0)
stats.AnchorPoint = Vector2.new(1, 0.5)
stats.BackgroundTransparency = 1
stats.TextColor3 = color3
stats.TextXAlignment = Enum.TextXAlignment.Right
stats.AutomaticSize = Enum.AutomaticSize.XY
stats.TextSize = 12
stats.Name = "Stats"
stats.Text = ""

function StatisticsBarChartUI.new(text, value, value2)
	local object = setmetatable({}, StatisticsBarChartUI)

	object.UI = frame:Clone()
	object.Entries = table.create(20)
	object.EntryData = table.create(20, 0)
	object.DataMaxLimit = value or 20
	object.UI.Title.Text = text
	local v = value2 or ""

	for i = 1, 20 do
		local frame4 = Instance.new("Frame")
		frame4.BorderSizePixel = 0
		frame4.AnchorPoint = Vector2.new(0, 1)
		frame4.Size = UDim2.new(0.05, 0, 0, 0)
		frame4.Position = UDim2.new((i - 1) / 20, 0, 1, 0)
		frame4.Parent = object.UI

		object.Entries[i] = frame4
	end

	for i = 1, 5 do
		local clone = stats:Clone()
		clone.Text = tostring(i * object.DataMaxLimit / 5) .. v
		clone.Position = UDim2.new(0, 0, (5 - i) * 0.2, 0)
		clone.Parent = object.UI

		local clone2 = frame2:Clone()
		clone2.Position = clone.Position
		clone2.BackgroundTransparency = 0.5
		clone2.Parent = object.UI
	end

	object.UI:GetPropertyChangedSignal("Visible"):Connect(function()
		if object.UI.Visible then
			object:Refresh()
		end
	end)

	return object
end

function StatisticsBarChartUI:Add(p)
	self.EntryData[20] = p

	for i = 1, 19 do
		self.EntryData[i] = self.EntryData[i + 1]
	end

	self:Refresh()
end

function StatisticsBarChartUI:Refresh()
	if not self.UI.Visible then
		return
	end

	for i, entry in ipairs(self.Entries) do
		local v = math.clamp(self.EntryData[i] / self.DataMaxLimit, 0, 1)
		entry.Size = UDim2.new(0.05, 0, v, 0)
		entry.BackgroundColor3 = color2:Lerp(color, v)
	end
end

return StatisticsBarChartUI