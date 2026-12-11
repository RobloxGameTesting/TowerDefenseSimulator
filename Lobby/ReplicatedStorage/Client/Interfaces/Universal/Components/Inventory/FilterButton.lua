local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement

local function Filter(props)
	local scale, v = ReactFlow.useSpring({ start = 1, target = 1, damper = 0.6, speed = 30 })

	return createElement("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(21, 21, 21),
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
		Position = props.position or UDim2.fromScale(0.512, 0.5),
		Size = props.size or UDim2.fromScale(0.67, 0.67),
		Text = "",
		TextColor3 = Color3.new(),
		TextScaled = true,
		Selectable = true,
		Active = true,
		[React.Event.MouseButton1Down] = function()
			v({ target = 0.9 })
		end,
		[React.Event.MouseButton1Up] = function()
			v({ target = 1.1 })

			props.onClick()
		end,
		[React.Event.MouseEnter] = function()
			v({ target = 1.1 })
		end,
		[React.Event.MouseLeave] = function()
			v({ target = 1 })
		end
	}, {
		uIScale = createElement("UIScale", { Scale = scale }),
		aspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
		imageLabel = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://120083696589185",
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.8)
		}, {
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
		}),
		uICorner = createElement("UICorner"),
		uIStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(7, 7, 7),
			Thickness = 2
		})
	})
end

return React.memo(Filter)