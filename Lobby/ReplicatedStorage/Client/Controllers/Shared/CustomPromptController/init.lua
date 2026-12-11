local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)

local KeyImageResolver = require(script.KeyImageResolver)

local prompt = ReplicatedStorage:WaitForChild("Assets").UI.Prompt
local parent = Create("ScreenGui", {
	Name = "ProximityPrompts",
	ResetOnSpawn = false,
	Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
})

local CustomPromptController = {}
local object = setmetatable({}, { __mode = "k" })
CustomPromptController.__index = CustomPromptController

function CustomPromptController.new(prompt2, p)
	local self = setmetatable(
		{
			maid = Maid.new(),
			prompt = prompt2,
			pressSpring = SpringClass.new(0, 0.5, 20),
			cashSpring = SpringClass.new(0, 1, 15)
		},
		CustomPromptController
	)

	self:constructor(prompt2, p)
	object[self] = true

	return self
end

function CustomPromptController:constructor(instance, p)
	local maid = self.maid
	local clone = prompt:Clone()

	self.promptUI = clone
	self.container = clone.Frame
	self.cashSpring.p = 0
	self.pressSpring.p = 0

	local frame = clone.Frame
	local textButton = clone.TextButton
	local frame2 = frame.InputFrame.Frame
	local buttonText = frame2.ButtonText
	local buttonImage = frame2.ButtonImage
	local circularProgressBar = frame2.CircularProgressBar
	local progress = circularProgressBar.Progress
	local buttonBackground = frame2.ButtonBackground
	self.buttonProgress = progress

	local image, text = KeyImageResolver(p, instance)
	assert(
		image or text,
		string.format(
			"ProximityPrompt %q has an unsupported keycode for rendering UI: %s",
			instance.Name,
			(tostring(instance.KeyboardKeyCode))
		)
	)

	if image then
		buttonImage.Image = image
		buttonBackground.Visible = false
		buttonText.Visible = false

		buttonImage.Visible = true
	else
		buttonBackground.Visible = true
		buttonText.Visible = true

		buttonImage.Visible = false
	end

	if text then
		buttonText.Text = text
	end

	if p == Enum.ProximityPromptInputType.Touch or instance.ClickablePrompt then
		local v = false
		clone.Active = true

		textButton.InputBegan:Connect(function(input)
			if
				(input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1)
				and input.UserInputState ~= Enum.UserInputState.Change
			then
				instance:InputHoldBegin()
				v = true
			end
		end)

		textButton.InputEnded:Connect(function(input)
			if
				(input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1)
				and v
			then
				v = false
				instance:InputHoldEnd()
			end
		end)
	end

	if instance.HoldDuration > 0 then
		maid:Mark(instance.PromptButtonHoldBegan:Connect(function()
			self:OnPromptHold()
		end))

		maid:Mark(instance.PromptButtonHoldEnded:Connect(function()
			self:OnPromptHoldEnd()
		end))

		local uiGradient = circularProgressBar.Gradient1.ImageLabel.UIGradient
		local uiGradient2 = circularProgressBar.Gradient2.ImageLabel.UIGradient
		circularProgressBar.Progress.Changed:Connect(function(p2)
			local v = math.clamp(p2 * 360, 0, 360)
			uiGradient.Rotation = math.clamp(v, 180, 360)
			uiGradient2.Rotation = math.clamp(v, 0, 180)
		end)
	end

	maid:Mark(instance.Triggered:Connect(function()
		self:OnPromptTriggered()
	end))

	maid:Mark(instance.TriggerEnded:Connect(function()
		self:OnPromptTriggerEnd()
	end))

	maid:Mark(instance.Changed:Connect(function()
		self:OnPromptUpdate(instance)
	end))

	self:OnPromptUpdate(instance)
	maid:Mark(clone)

	for _, descendant in ipairs(clone:GetDescendants()) do
		if descendant:IsA("ImageButton") or descendant:IsA("ImageLabel") then
			descendant.ImageTransparency = 0
		elseif descendant:IsA("TextLabel") then
			descendant.TextTransparency = 0
		elseif descendant:IsA("UIStroke") then
			descendant.Transparency = 0.4
		end
	end

	clone.Adornee = instance.Parent
	clone.Parent = parent
end

function CustomPromptController:Destroy()
	object[self] = nil
	self.maid:Sweep()
end

function CustomPromptController:Update()
	local scale = 1 + self.pressSpring.p
	local p = math.round(self.cashSpring.p)

	local container = self.container

	container.ActionText.Value.Text = string.format("$%s", Comma(p))
	container.InputFrame.Frame.UIScale.Scale = scale
end

function CustomPromptController:Show()
	self.container.Visible = true
	self.container.UIScale.Scale = 0

	TweenService:Create(self.container.UIScale, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
		Scale = 1.5
	}):Play()
end

function CustomPromptController:Hide()
	local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quint)
	local tweenInfo2 = TweenInfo.new(0.2, Enum.EasingStyle.Quint)

	local container = self.container
	TweenService:Create(container.UIScale, tweenInfo, { Scale = 0 }):Play()
	TweenService:Create(container.ObjectText.UIStroke, tweenInfo2, { Transparency = 1 }):Play()

	TweenService:Create(container.ActionText.Value.UIStroke, tweenInfo2, { Transparency = 1 }):Play()

	task.wait(0.3)

	self.container.Visible = false
end

function CustomPromptController:OnPromptUpdate(data)
	local container = self.container
	local value = container.ActionText.Value
	local objectText = container.ObjectText

	local v = tonumber((data.ActionText:gsub("[^%d]", "")))

	if v == nil then
		container.ActionText.Visible = false
	else
		self.cashSpring.t = v
	end

	value.Text = data.ActionText
	objectText.Text = data.ObjectText
	value.AutoLocalize = data.AutoLocalize
	value.RootLocalizationTable = data.RootLocalizationTable

	objectText.AutoLocalize = data.AutoLocalize
	objectText.RootLocalizationTable = data.RootLocalizationTable
end

function CustomPromptController:OnPromptTriggered()
	self.pressSpring.t = -0.2
end

function CustomPromptController:OnPromptTriggerEnd()
	self.pressSpring.t = 0
end

function CustomPromptController:OnPromptHold()
	local tweenInfo = TweenInfo.new(0.2)

	local holdDuration = self.prompt.HoldDuration
	local buttonProgress = self.buttonProgress

	local container = self.container
	local objectText = container.ObjectText
	local actionText = container.ActionText
	local inputFrame = container.InputFrame

	buttonProgress.Value = 0
	self.pressSpring.t = 0.4

	TweenService:Create(objectText, tweenInfo, {
		Position = UDim2.new(0, 0, 1, -28),
		TextTransparency = 1
	}):Play()

	TweenService:Create(objectText.UIStroke, tweenInfo, { Transparency = 1 }):Play()

	TweenService:Create(actionText, tweenInfo, { Position = UDim2.new(1, 0, 1, 0) }):Play()

	TweenService:Create(actionText.Icon, tweenInfo, { ImageTransparency = 1 }):Play()

	TweenService:Create(actionText.Value, tweenInfo, { TextTransparency = 1 }):Play()

	TweenService:Create(actionText.Value.UIStroke, tweenInfo, { Transparency = 1 }):Play()

	TweenService:Create(inputFrame, TweenInfo.new(0.4), { Position = UDim2.fromScale(0.5, 0.5) }):Play()

	TweenService:Create(self.buttonProgress, TweenInfo.new(holdDuration), { Value = 1 }):Play()
end

function CustomPromptController:OnPromptHoldEnd()
	local tweenInfo = TweenInfo.new(0.2)

	local buttonProgress = self.buttonProgress

	local container = self.container
	local objectText = container.ObjectText
	local actionText = container.ActionText
	local inputFrame = container.InputFrame

	buttonProgress.Value = 1
	self.pressSpring.t = 0

	TweenService:Create(objectText, tweenInfo, {
		Position = UDim2.new(0.5, 0, 1, -28),
		TextTransparency = 0
	}):Play()

	TweenService:Create(objectText.UIStroke, tweenInfo, { Transparency = 0.4 }):Play()

	TweenService:Create(actionText, tweenInfo, { Position = UDim2.new(0.5, 0, 1, 0) }):Play()

	TweenService:Create(actionText.Icon, tweenInfo, { ImageTransparency = 0 }):Play()

	TweenService:Create(actionText.Value, tweenInfo, { TextTransparency = 0 }):Play()

	TweenService:Create(actionText.Value.UIStroke, tweenInfo, { Transparency = 0.4 }):Play()

	TweenService:Create(inputFrame, TweenInfo.new(0.4), { Position = UDim2.new(0.5, 0, 0, 20) }):Play()

	TweenService:Create(self.buttonProgress, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {
		Value = 0
	}):Play()
end

ProximityPromptService.PromptShown:Connect(function(p, p2)
	if p.Style == Enum.ProximityPromptStyle.Default then
		return nil
	end

	local v = CustomPromptController.new(p, p2)

	v:Show()
	p.PromptHidden:Wait()

	v:Hide()
	v:Destroy()
end)

RunService:UnbindFromRenderStep("UPDATE_PROMPT_SPRINGS")
RunService:BindToRenderStep("UPDATE_PROMPT_SPRINGS", Enum.RenderPriority.First.Value, function()
	for k in pairs(object) do
		k:Update()
	end
end)

return CustomPromptController