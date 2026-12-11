local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local SpotLight = require(script.Parent.SpotLight)

local function darken(color: Color3, p: number) -- 1 equivalent call inferred from this helper
	return color:Lerp(Color3.new(), p)
end

local function tween(instance, goal) -- 2 equivalent calls inferred from this helper
	TweenService:Create(instance, TweenInfo.new(0.1, Enum.EasingStyle.Linear), goal):Play()
end

return function(data)
	local frame = Instance.new("Frame")
	frame.Position = data.Position or UDim2.new(0, 0, 1, 40)
	frame.Size = data.Size or UDim2.fromOffset(200, 60)
	frame.SizeConstraint = data.SizeConstraint or Enum.SizeConstraint.RelativeXY
	frame.AnchorPoint = data.AnchorPoint or Vector2.new(0.5, 0.5)
	frame.BackgroundTransparency = 1
	frame.Visible = data.Visible == nil or data.Visible
	frame.LayoutOrder = data.LayoutOrder or 0

	if data.ZIndex then
		frame.ZIndex = data.ZIndex
	end

	local transparency = data.Transparency or 0
	local color = data.Color or Color3.fromRGB(150, 150, 150)
	local visible

	if data.Text == nil then
		visible = false
	else
		visible = data.Text ~= ""
	end

	local v = data.Animate == nil or data.Animate
	local active = data.Active == nil or data.Active
	local flag = false
	local flag2 = false

	local button = Instance.new("ImageButton")
	button.Name = "Button"
	button.Position = UDim2.fromScale(0.5, 0.5)
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Size = UDim2.fromScale(1, 1)
	button.Selectable = true
	button.Active = active
	button.AutoButtonColor = false
	button.BorderSizePixel = 0
	button.BackgroundTransparency = visible and 1 or transparency
	button.BackgroundColor3 = color
	button.Image = "rbxassetid://8429088937"
	button.ImageColor3 = color
	button.ImageTransparency = not visible and 1 or transparency
	button.ScaleType = Enum.ScaleType.Slice
	button.SliceCenter = Rect.new(8, 8, 152, 32)
	button.Parent = frame

	if data.ZIndex then
		button.ZIndex = data.ZIndex
	end

	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Parent = button

	local parent = Instance.new("TextLabel")
	parent.Name = "Value"
	parent.AnchorPoint = Vector2.new(0.5, 0.5)
	parent.Position = UDim2.fromScale(0.625, 0.5)
	parent.Size = UDim2.new(0, 0, 0.5, 0)
	parent.AutomaticSize = Enum.AutomaticSize.X
	parent.BackgroundTransparency = 1
	parent.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

	parent.LayoutOrder = 3
	parent.RichText = data.RichText == true
	parent.Text = data.Text or ""
	parent.TextColor3 = data.TextColor or Color3.new(1, 1, 1)
	parent.TextScaled = true
	parent.TextTransparency = transparency
	parent.TextXAlignment = Enum.TextXAlignment.Center
	parent.TextYAlignment = Enum.TextYAlignment.Center
	parent.Visible = visible
	parent.Parent = button

	if data.ZIndex then
		parent.ZIndex = data.ZIndex
	end

	local uiStroke = Instance.new("UIStroke")
	uiStroke.Name = "UIStroke"
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	uiStroke.Color = data.TextStrokeColor or Color3.new()
	uiStroke.LineJoinMode = Enum.LineJoinMode.Miter
	uiStroke.Thickness = 2
	uiStroke.Transparency = data.TextStrokeTransparency or transparency
	uiStroke.Parent = parent

	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(visible and 0.25 or 0.5, 0.5)
	icon.Size = UDim2.fromScale(0.7, 0.7)
	icon.SizeConstraint = Enum.SizeConstraint.RelativeYY
	icon.BackgroundTransparency = 1
	icon.Image = data.Icon or "rbxassetid://8437655886"
	icon.ImageTransparency = transparency
	icon.LayoutOrder = 2
	icon.Visible = data.Icon ~= nil and data.Icon ~= ""
	icon.Parent = button

	if data.ZIndex then
		icon.ZIndex = data.ZIndex
	end

	local uiScale

	if data.NoScale == true then
		uiScale = nil
	else
		uiScale = Instance.new("UIScale")
		uiScale.Parent = button
	end

	local function setScale(scale: number) -- 4 equivalent calls inferred from this helper
		if uiScale and v then
			tween(uiScale, { Scale = scale }) -- inferred equivalent call
		end
	end

	local function updateVisuals()
		local v2

		if flag and active then
			v2 = darken(color, 0.4) -- inferred equivalent call
		else
			v2 = color
		end

		tween(button, { BackgroundColor3 = v2, ImageColor3 = v2 }) -- inferred equivalent call

		if active then
			if flag2 then
				setScale(0.9) -- inferred equivalent call
			elseif flag then
				setScale(1.1) -- inferred equivalent call
			else
				setScale(1) -- inferred equivalent call
			end
		else
			setScale(1) -- inferred equivalent call
		end
	end

	local connections = {}

	table.insert(connections, button.MouseButton1Down:Connect(function()
		flag2 = true
		updateVisuals()
	end))

	table.insert(connections, button.MouseButton1Up:Connect(function()
		if RunService:IsRunning() then
			local v2 = data.ClickSound == nil and "Click" or data.ClickSound

			if v2 ~= "" then
				Sound(v2):Play()
			end
		end

		if v then
			if not flag2 then
				return
			end

			flag2 = false
		end

		updateVisuals()

		if data.Clicked then
			data.Clicked()
		end
	end))

	table.insert(connections, button.MouseEnter:Connect(function()
		flag = true
		updateVisuals()

		if data.MouseEnter then
			data.MouseEnter()
		end
	end))

	table.insert(connections, button.MouseLeave:Connect(function()
		flag = false
		flag2 = false
		updateVisuals()

		if data.MouseLeave then
			data.MouseLeave()
		end
	end))

	table.insert(connections, button:GetPropertyChangedSignal("Active"):Connect(function()
		active = button.Active
		updateVisuals()
	end))

	frame.Destroying:Once(function()
		for _, connection in connections do
			connection:Disconnect()
		end
	end)

	if data.SpotLight then
		local spotLight = SpotLight({ Name = data.SpotLight, Target = button })

		spotLight.Parent = frame
	end

	return frame
end