local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JSONFormatter = require(ReplicatedStorage.Shared.Modules.JSONFormatter)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local channel = Network.Channel("StatEditor")

local text = ""

local screenGui = Instance.new("ScreenGui")
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.Enabled = false

local statEditorExport = Instance.new("Frame")
statEditorExport.AnchorPoint = Vector2.new(0.5, 0.5)
statEditorExport.Position = UDim2.fromScale(0.5, 0.5)
statEditorExport.Size = UDim2.fromScale(0.5, 0.5)
statEditorExport.Name = "StatEditorExport"
statEditorExport.Parent = screenGui

local textButton = Instance.new("TextButton")
textButton.Parent = statEditorExport
textButton.AnchorPoint = Vector2.new(1, 1)
textButton.Size = UDim2.fromScale(0.1, 0.1)
textButton.Font = Enum.Font.GothamBold
textButton.Position = UDim2.fromScale(1, 0)
textButton.TextScaled = true
textButton.Text = "X"
textButton.Parent = statEditorExport

local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
uiAspectRatioConstraint.AspectRatio = 1
uiAspectRatioConstraint.Parent = textButton

textButton.MouseButton1Click:Connect(function()
	screenGui.Enabled = false
end)

local textLabel = Instance.new("TextLabel")
textLabel.AnchorPoint = Vector2.new(0.5, 1)
textLabel.Position = UDim2.fromScale(0.5, 0)
textLabel.Size = UDim2.fromScale(0.7, 0.1)
textLabel.Font = Enum.Font.GothamBold
textLabel.BackgroundTransparency = 1
textLabel.TextColor3 = Color3.new(1, 1, 1)
textLabel.Text = "Press Ctrl+A to select all and Ctrl+C to copy"
textLabel.Parent = statEditorExport
textLabel.TextScaled = true

local scrollingFrame = Instance.new("ScrollingFrame")
scrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollingFrame.Size = UDim2.fromScale(1, 1)
scrollingFrame.CanvasSize = UDim2.fromScale(0, 0)
scrollingFrame.Parent = statEditorExport

local textBox = Instance.new("TextBox")
textBox.BackgroundTransparency = 1
textBox.AnchorPoint = Vector2.new(0.5, 0.5)
textBox.Position = UDim2.fromScale(0.5, 0.5)
textBox.Size = UDim2.fromScale(0.8, 0)
textBox.TextXAlignment = Enum.TextXAlignment.Left
textBox.TextYAlignment = Enum.TextYAlignment.Top
textBox.AutomaticSize = Enum.AutomaticSize.Y
textBox.Parent = scrollingFrame
textBox.ClearTextOnFocus = false
textBox.Changed:Connect(function()
	if textBox.Text ~= text then
		textBox.Text = text
	end
end)

screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

channel:On("Show", function(p)
	text = JSONFormatter(HttpService:JSONEncode(p))
	textBox.Text = text

	screenGui.Enabled = true
end)

return true