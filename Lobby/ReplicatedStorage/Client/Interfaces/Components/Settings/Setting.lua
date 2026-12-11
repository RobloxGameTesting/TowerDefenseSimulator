local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local ToggleButton = require(ReplicatedStorage.Client.Interfaces.Components.ToggleButton)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local object = setmetatable({}, {
	__index = function(p, childName)
		local child = script.Parent.Custom:FindFirstChild(childName)
		local module

		if child then
			module = require(child)
			rawset(p, childName, module)
		end

		return module
	end
})

local function CreateSetting(props)
	local kind = props.Type or ""
	local updateSetting = props.UpdateSetting or function(_: string, _) end

	if kind == "Switch" then
		return createElement(ToggleButton, {
			Enabled = props.Current,
			Clicked = function()
				updateSetting(props.Name, not props.Current)
			end,
			SwitchProps = props.SwitchProps or {}
		})
	end

	if object[kind] then
		return createElement(object[kind], {
			Default = props.Default,
			Properties = props.Properties,
			Current = props.Current,
			Clicked = function(p)
				updateSetting(props.Name, p)
			end
		})
	end

	warn("No setting type found for " .. kind)
end

return function(props)
	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(121, 121, 121),
		BorderSizePixel = 0,
		Size = props.Size or UDim2.new(1, 0, 0, 80),
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		LayoutOrder = props.LayoutOrder
	}, {
		imageLabel = createElement(ImageLabel, {
			Image = "rbxassetid://" .. (props.Icon or 0),
			AnchorPoint = props.IconAnchorPoint or Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = props.IconPosition or UDim2.new(0, 6, 0.5, 0),
			Size = props.IconSize or UDim2.fromOffset(64, 64),
			ZIndex = 1
		}),
		title = createElement(TextLabel, {
			FontWeight = "Bold",
			Text = props.Title,
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(80, 12),
			Size = UDim2.new(1, -180, 0, 28),
			ZIndex = 1,
			AnchorPoint = Vector2.zero,
			StrokeThickness = 2,
			StrokeTransparency = 0.5
		}),
		description = createElement(TextLabel, {
			FontWeight = "Medium",
			Text = props.Description,
			TextColor3 = Color3.fromRGB(0, 0, 0),
			TextTransparency = 0.5,
			TextSize = 18,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(80, 44),
			Size = UDim2.new(1, -180, 0, 24),
			ZIndex = 3,
			AnchorPoint = Vector2.zero
		}, {
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 20 })
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		button = createElement(CreateSetting, props.Value or {})
	})
end