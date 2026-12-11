local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ui = ReplicatedStorage.Shared.UI

local Fusion = require(ui.Fusion)
local Scale = require(ui.Components.Scale)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local Elements = require(script.Parent.Elements)
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent
local OnChange = Fusion.OnChange
local Computed = Fusion.Computed
local Tween = Fusion.Tween
local value = Fusion.Value
local New = Fusion.New
local Spring = Fusion.Spring

local clone = Elements.Button:Clone()
local clone2 = clone.Icon:Clone()
clone.Icon:Destroy()

local ViewController2 = require(script.Parent.Parent.Controllers.ViewController)
ViewController = ViewController2
local SpotLight2 = require(script.Parent.SpotLight)
SpotLight = SpotLight2

local function Darken(p, p2) -- 1 equivalent call inferred from this helper
	return p:Lerp(Color3.new(), p2)
end

return function(props)
	local clone3 = clone:Clone()
	local clone4 = clone2:Clone()

	local transparency = props.Transparency or 0
	local color = props.Color or clone3.ImageColor3
	local animate = props.Animate
	local v = animate == nil or animate

	local clicking = props.Clicking or value(false)
	local hovering = props.Hovering or value(false)
	local active = props.Active or value(true)
	local v2 = props.Text and props.Text ~= ""

	local image = Computed(function()
		if not props.Icon then
			return ""
		end

		if typeof(props.Icon) == "string" then
			return props.Icon
		end

		return props.Icon:get() or ""
	end)

	local tween = Tween(Computed(function()
		local selected = color

		if typeof(selected) ~= "Color3" then
			selected = selected:get()
		end

		if hovering:get() and active:get() then
			return (Darken(selected, 0.4)) -- inferred equivalent call
		end

		return selected
	end), TweenInfo.new(0.1, Enum.EasingStyle.Linear))

	local hydrate = Hydrate(clone3)
	local v3 = {
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Selectable = true,
		BorderSizePixel = 0,
		BackgroundTransparency = v2 and 1 or transparency,
		BackgroundColor3 = tween,
		ImageTransparency = not v2 and 1 or transparency,
		ImageColor3 = tween,
		[OnEvent("MouseButton1Down")] = function()
			clicking:set(true)
		end,
		[OnEvent("MouseButton1Up")] = function()
			if RunService:IsRunning() then
				local clickSound = props.ClickSound
				local v3 = clickSound == nil and "Click" or clickSound

				if v3 ~= "" then
					Sound(v3):Play()
				end
			end

			if v then
				if not clicking:get() then
					return
				end

				clicking:set(false)
			end

			if props.Clicked then
				props.Clicked()
			end
		end,
		[OnChange("Active")] = function(p)
			active:set(p)
		end,
		[OnEvent("MouseEnter")] = function()
			hovering:set(true)

			if props.MouseEnter then
				props.MouseEnter()
			end
		end,
		[OnEvent("MouseLeave")] = function()
			hovering:set(false)
			clicking:set(false)

			if props.MouseLeave then
				props.MouseLeave()
			end
		end
	}
	local v4

	if not props.NoScale then
		v4 = Scale({
			Scale = Spring(Computed(function(): number
				if not v then
					return 1
				end

				local v5 = clicking:get()
				local v6 = hovering:get()

				if not active:get() then
					return 1
				end

				if v5 then
					return 0.9
				end

				return if v6 then 1.1 else 1
			end), 50, 0.6)
		}) or nil
	end

	local v5 = New("UICorner")({
		CornerRadius = UDim.new(0, v2 and 0 or 6)
	})

	local v6 = New("UIStroke")({
		Thickness = v2 and 0 or 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Transparency = v2 and 1 or 0.5,
		Color = tween
	})

	local hydrate2 = Hydrate(clone4)
	local anchorPoint

	if not v2 then
		anchorPoint = Vector2.new(0.5, 0.5)
	end

	local position

	if not v2 then
		position = UDim2.fromScale(0.5, 0.5)
	end

	v3[Children] = {
		v4,
		v5,
		v6,
		hydrate2({
			AnchorPoint = anchorPoint,
			Position = position,
			Image = image,
			ImageTransparency = transparency,
			Visible = Computed(function(): boolean
				local v7 = image:get()
				return v7 ~= nil and v7 ~= ""
			end)
		}),
		Hydrate(clone3.Value)({
			Size = UDim2.new(UDim.new(0, 0), clone3.Value.Size.Y),
			Visible = v2 and true or false,
			AutomaticSize = Enum.AutomaticSize.X,
			RichText = props.RichText,
			Text = not v2 and "" or props.Text,
			TextColor3 = props.TextColor,
			TextTransparency = transparency,
			LayoutOrder = 3,
			TextXAlignment = Computed(function()
				local v7 = image:get()

				if v7 == nil or v7 == "" then
					return Enum.TextXAlignment.Center
				end

				return Enum.TextXAlignment.Left
			end),
			[Children] = { Hydrate(clone3.Value.UIStroke)({
					Color = props.TextStrokeColor,
					Transparency = props.TextStrokeTransparency or transparency,
					LineJoinMode = Enum.LineJoinMode.Miter
				}) }
		}),
		props[Children]
	}
	local target = hydrate(v3)

	return New("Frame")({
		Position = props.Position or clone3.Position,
		Size = props.Size or clone3.Size,
		SizeConstraint = props.SizeConstraint or clone3.SizeConstraint,
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Visible = props.Visible,
		ZIndex = props.ZIndex,
		LayoutOrder = props.LayoutOrder,
		[Children] = { target, props.SpotLight and SpotLight({
				Name = props.SpotLight,
				Target = target
			}) or nil }
	})
end