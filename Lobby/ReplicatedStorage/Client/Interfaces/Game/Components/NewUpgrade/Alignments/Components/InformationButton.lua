local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages

local BaseComponents = script.Parent.Parent.BaseComponents

local Hooks = Interfaces.Hooks

local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement

return React.memo(function(props)
	local v = useTransparencyModifier(props.Transparency)

	local scale, v2 = ReactFlow.useSpring({ start = 1, target = 1, damper = 0.7, speed = 55 })

	local v3, v4 = ReactFlow.useSpring({ start = 0, target = 0, damper = 0.6, speed = 34 })

	local rotation, v5 = ReactFlow.useSpring({ start = 0, target = 0, damper = 0.7, speed = 8 })

	local v6, v7 = ReactFlow.useSpring({ start = 0, target = 0, damper = 0.5, speed = 15 })

	React.useEffect(function()
		if not props.Visible then
			return
		end

		v2({ start = 0, target = 1 })

		v5({ start = -720, target = 0 })

		v7({ start = -520, target = 0 })
	end, { props.Visible })

	return createElement("Frame", {
		Size = UDim2.fromScale(0.15, 0.15),
		Position = v6:map(function(p)
			return (props.Position or UDim2.fromScale(0.5, 0.5)) + UDim2.fromScale(0, -p / 1200)
		end),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = v3:map(function(p)
			return Color3.fromRGB(37, 94, 128):Lerp(Color3.new(0, 0, 0), p)
		end),
		BackgroundTransparency = v(0),
		Rotation = rotation,
		ZIndex = 9999
	}, {
		InformationLabel = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/Inconsolata.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = "?",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextWrapped = true,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			TextTransparency = v(0)
		}, {
			uIStroke = React.createElement("UIStroke", { Thickness = 3, Transparency = v(0.72) })
		}),
		Button = createElement("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			[React.Event.MouseEnter] = function()
				v2({ target = 1.15 })
				v4({ target = 0.3 })
			end,
			[React.Event.MouseLeave] = function()
				v2({ target = 1 })
				v4({ target = 0 })
			end,
			[React.Event.MouseButton1Down] = function()
				v2({ target = 0.8 })
				v4({ target = 0.5 })
			end,
			[React.Event.MouseButton1Up] = function()
				v2({ target = 1.15 })
				v4({ target = 0.3 })

				if props.OnToggle then
					props.OnToggle()
				end
			end
		}),
		UIStroke = createElement("UIStroke", {
			Color = props.Color or Color3.fromRGB(65, 179, 255),
			Thickness = 3,
			Transparency = v(0)
		}),
		UIScale = createElement("UIScale", { Scale = scale }),
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
	})
end)