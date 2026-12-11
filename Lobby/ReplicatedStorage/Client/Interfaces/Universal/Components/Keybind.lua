local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local useKeybind = require(ReplicatedStorage.Client.Interfaces.Hooks.useKeybind)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local createElement = React.createElement

local v = {
	Bumper = "http://www.roblox.com/asset/?id=4833778049",
	PC = "http://www.roblox.com/asset/?id=6362342133",
	Console = "http://www.roblox.com/asset/?id=4833777853",
	DoubleTap = "http://www.roblox.com/asset/?id=4833808674",
	LMB = "http://www.roblox.com/asset/?id=6429468581",
	RMB = "http://www.roblox.com/asset/?id=6429468711"
}

local v2 = {
	[Enum.KeyCode.LeftShift] = "LSFT",
	[Enum.KeyCode.RightShift] = "RSFT",
	[Enum.UserInputType.MouseButton1] = "MB1",
	[Enum.UserInputType.MouseButton2] = "MB2",
	[Enum.UserInputType.MouseButton3] = "MB3"
}

return function(props)
	local v3 = useKeybind({ Key = props.Key })

	local v4, v5 = ReactFlow.useSpring({ target = 0, start = 0, speed = 30, damper = 0.5 })

	local v6 = v3:getValue()

	useReactBindings(function(p)
		if p == v6 then
			return
		end

		v6 = p

		if props.CallBack then
			props.CallBack(p)
		end

		v5({
			target = p and 0.5 or 0
		})
	end, { v3 })

	local text = v2[props.Key] or props.Key.Name

	local v7 = UserInputService.GamepadEnabled and UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1
	local image

	if props.Key:IsA("KeyCode") then
		image = UserInputService:GetImageForKeyCode(props.Key)

		local stringForKeyCode = UserInputService:GetStringForKeyCode(props.Key)

		if stringForKeyCode and stringForKeyCode ~= "" then
			text = stringForKeyCode
		end
	end

	local v8 = props.ForceConsole and true or v7

	if props.Icon then
		image = v[props.Icon] or props.Icon
		text = ""
		v8 = true
	end

	local v9, v10 = React.useBinding(0)

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = props.BackgroundTransparency or 0.5,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = props.Position or UDim2.fromScale(0.841, 0.5),
		Size = v9:map(function(p)
			return UDim2.fromOffset(61 + p + 50 / (props.ScaleMultiplier or 1), 58)
		end),
		LayoutOrder = props.Layout
	}, {
		uIScale = createElement("UIScale", {
			Scale = props.ScaleMultiplier or 1
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) }),
		uIStroke = createElement("UIStroke", { Thickness = 3, Transparency = 0.43 }),
		bind = createElement("Frame", {
			BackgroundColor3 = v3:map(function(p)
				return p and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 0, 0)
			end),
			BackgroundTransparency = 0.5,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(0, 35.5, 0.5, 0),
			Size = UDim2.fromOffset(61, 50),
			AnchorPoint = Vector2.new(0.5, 0.5)
		}, {
			uICorner1 = createElement("UICorner"),
			uIScale = createElement("UIScale", {
				Scale = v4:map(function(p)
					return 1 - p / 3
				end)
			}),
			bindImage = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = image,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(30, 30),
				ScaleType = Enum.ScaleType.Fit
			}, {
				uiScale = createElement("UIScale", {
					Scale = props.IconSize or 1
				})
			}),
			text = createElement(TextLabel, {
				FontWeight = "Heavy",
				Text = text,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				Position = UDim2.fromScale(0.0544, 0.12),
				AnchorPoint = Vector2.zero,
				Size = UDim2.fromOffset(53, 38),
				Visible = not v8,
				StrokeThickness = 2,
				StrokeTransparency = 0.4
			})
		}),
		actionText = createElement(TextLabel, {
			FontWeight = "Bold",
			Text = props.ActionText,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			AnchorPoint = Vector2.new(0, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			Position = UDim2.new(0, 75, 0.5, 0),
			Size = UDim2.fromOffset(0, 33),
			StrokeTransparency = 0.57,
			StrokeThickness = 2,
			[React.Change.AbsoluteSize] = function(p)
				v10(p.AbsoluteSize.X)
			end
		})
	})
end