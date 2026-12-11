local StatisticsUI = {}
StatisticsUI.__index = StatisticsUI

local frame = Instance.new("Frame")
frame.BackgroundTransparency = 1
frame.AnchorPoint = Vector2.new(1, 0)
frame.Size = UDim2.new(0.5, 0, 0.5, 0)
frame.Position = UDim2.new(1, -5, 0, 5)

local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
uiAspectRatioConstraint.AspectRatio = 1.5
uiAspectRatioConstraint.Parent = frame

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.FillDirection = Enum.FillDirection.Vertical
uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
uiListLayout.Parent = frame

local stats = Instance.new("TextButton")
stats.Font = Enum.Font.Gotham
stats.Size = UDim2.new(0, 0, 0, 0)
stats.BackgroundTransparency = 1
stats.TextColor3 = Color3.new(1, 1, 1)
stats.TextXAlignment = Enum.TextXAlignment.Right
stats.AutomaticSize = Enum.AutomaticSize.XY
stats.TextSize = 12
stats.RichText = true
stats.Name = "Stats"
stats.Text = ""

StatisticsUI.RootUI = frame

function StatisticsUI.new()
	local self = setmetatable({}, StatisticsUI)

	self.UI = stats:Clone()
	self.UI.Parent = frame

	return self
end

function StatisticsUI.UpdateMS(p, name, p2, p3, p4)
	local v = p3 <= p2 and "#FF4F4F" or p3 * 0.5 <= p2 and "#DDDB6D" or "#71DD6D"

	p.UI.Name = name

	p.UI.Text = name .. string.format("<font color=\"%s\">%s ms</font>", v, string.format("%.2f", p2))

	if p4 then
		p.UI.Text = p.UI.Text .. "\n"
	end
end

return StatisticsUI