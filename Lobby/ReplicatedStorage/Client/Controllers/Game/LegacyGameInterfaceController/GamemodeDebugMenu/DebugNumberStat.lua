local DebugNumberStat = {}
DebugNumberStat.__index = DebugNumberStat

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)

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

function DebugNumberStat.new(parent, p: string, p2: number, flag: boolean?)
	local self = setmetatable({}, DebugNumberStat)

	self.UI = stats:Clone()
	self.UI.Parent = parent

	self:Update(p, p2, flag)

	return self
end

function DebugNumberStat:Update(name: string, p: number, flag: boolean?)
	name ..= ": "

	self.UI.Name = name

	self.UI.Text = name .. string.format("<font color=\"%s\">%s</font>", "#71DD6D", Comma(p))

	if flag then
		self.UI.Text = self.UI.Text .. "\n"
	end
end

return DebugNumberStat