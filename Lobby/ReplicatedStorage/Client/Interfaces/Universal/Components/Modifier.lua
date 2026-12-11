local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local RuntimeLib = require(ReplicatedStorage2:WaitForChild("rbxts"):WaitForChild("RuntimeLib"))
local React = require(ReplicatedStorage.Shared.UI.React)

local useBinding = React.useBinding
local import = RuntimeLib.import
local script2 = script
local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
local v = import(script2, ReplicatedStorage3, "Client", "Interfaces", "Hooks", "useReactBindings")

local import2 = RuntimeLib.import
local script3 = script
local ReplicatedStorage4 = game:GetService("ReplicatedStorage")
local v2 = import2(script3, ReplicatedStorage4, "Client", "Interfaces", "Hooks", "useSpring")

local import3 = RuntimeLib.import
local script4 = script
local ReplicatedStorage5 = game:GetService("ReplicatedStorage")
local v3 = import3(script4, ReplicatedStorage5, "Client", "Interfaces", "Components", "Tooltip")

local import4 = RuntimeLib.import
local script = script
local ReplicatedStorage6 = game:GetService("ReplicatedStorage")
local v4 = import4(script, ReplicatedStorage6, "Client", "Interfaces", "Hooks", "useScale")

local udim = UDim2.fromScale(1, 1)

return {
	Modifier = function(props)
		local v5 = useBinding(true)

		if props.Visible ~= nil then
			v5 = props.Visible
		end

		local v6, v7 = useBinding(false)
		local scale, v8 = v2(1, 1, 20, true)
		local textSize = math.clamp(14 * v4(1.3), 8, 14)
		v(function(p, p2)
			v8(p and (p2 and 1.2 or 1) or 0)
		end, { v5, v6 })
		local v9 = {
			key = props.key,
			Size = udim,
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			LayoutOrder = props.LayoutOrder,
			Position = props.Position,
			AnchorPoint = props.AnchorPoint,
			BackgroundTransparency = 1
		}

		local v10 = {}
		local v11 = #v10

		local backgroundColor3 = props.BackgroundColor3
		local function fn(p) -- 1 equivalent call inferred from this helper
			return p or Color3.fromRGB(39, 39, 39)
		end

		local backgroundColor

		if type(backgroundColor3) == "table" then
			backgroundColor = backgroundColor3:map(function(p)
				return fn(p)
			end)
		else
			backgroundColor = fn(backgroundColor3) -- inferred equivalent call
		end

		local backgroundTransparency = props.BackgroundTransparency
		local function fn2(p)
			return 0.5 + 0.5 * (p == nil and 0 or p)
		end

		local backgroundTransparency3

		if type(backgroundTransparency) == "table" then
			backgroundTransparency3 = backgroundTransparency:map(function(p)
				return fn2(p)
			end)
		else
			backgroundTransparency3 = 0.5 + 0.5 * (backgroundTransparency == nil and 0 or backgroundTransparency)
		end

		local v12 = {
			Text = "",
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = backgroundTransparency3,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			AutoButtonColor = false,
			[React.Event.MouseEnter] = function()
				return v7(true)
			end,
			[React.Event.MouseLeave] = function()
				return v7(false)
			end
		}

		local element = React.createElement("UIScale", { key = "UIScale", Scale = scale })

		local createElement = React.createElement
		local icon = props.Icon
		local function fn3(p) -- 1 equivalent call inferred from this helper
			if p == nil then
				return ""
			end

			return "rbxassetid://" .. tostring(p)
		end

		local image

		if type(icon) == "table" then
			image = icon:map(function(p)
				return fn3(p)
			end)
		else
			image = fn3(icon) -- inferred equivalent call
		end

		local children = {
			element,
			createElement("ImageLabel", {
				Image = image,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -16, 1, -16),
				ScaleType = Enum.ScaleType.Fit,
				ImageTransparency = 0,
				key = "Icon"
			})
		}

		local v13 = #children
		local v14

		if props.AdditionalText ~= nil then
			v14 = React.createElement("TextLabel", {
				Text = props.AdditionalText,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = textSize,
				TextTransparency = 0,
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.fromScale(1, 1),
				Size = UDim2.new(1, 0, 0, 20),
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Center,
				key = "Title"
			}, { React.createElement("UIStroke", {
					Thickness = 1,
					Transparency = 0.5,
					Color = Color3.fromRGB(0, 0, 0)
				}) })
		end

		if v14 then
			children[v13 + 1] = v14
		end

		local count = #children
		children[count + 1] = React.createElement("UICorner", {
			key = "UICorner",
			CornerRadius = UDim.new(1, 0)
		})

		local v15 = count + 2
		local createElement2 = React.createElement

		local backgroundTransparency2 = props.BackgroundTransparency
		local function fn4(p)
			return 0.2 + 0.8 * (p == nil and 0 or p)
		end

		local imageTransparency

		if type(backgroundTransparency2) == "table" then
			imageTransparency = backgroundTransparency2:map(function(p)
				return fn4(p)
			end)
		else
			imageTransparency = 0.2 + 0.8 * (backgroundTransparency2 == nil and 0 or backgroundTransparency2)
		end

		children[v15] = createElement2("ImageLabel", {
			Image = "rbxassetid://9073106548",
			ImageTransparency = imageTransparency,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(39, 39, 39, 39),
			SliceScale = 1.25,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 8, 1, 8),
			ZIndex = -1,
			key = "DropShadow"
		})

		children[count + 3] = React.createElement(v3, {
			key = "ModifierTooltip",
			Name = "Modifier:" .. props.Name,
			Header = props.Title,
			Subject = props.Subject,
			Content = props.TooltipContent or {
				{ Text = props.Description }
			}
		})

		v10[v11 + 1] = React.createElement("TextButton", v12, children)
		return React.createElement("Frame", v9, v10)
	end
}