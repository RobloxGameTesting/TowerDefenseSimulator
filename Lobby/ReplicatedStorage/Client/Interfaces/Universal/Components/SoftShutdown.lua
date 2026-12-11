local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useTween = ReactFlow.useTween
local useEffect = React.useEffect
local useBinding = React.useBinding
local createElement = React.createElement

local function SoftShutdown(props)
	local visible = props.Visible ~= false
	local ellipsis = props.ellipsis ~= false

	local title = props.title or "Rebooting servers for an update"
	local subText = props.subText or "Teleporting you back in a moment!"

	local v, v2 = useBinding("")
	local rotation, v3 = useTween({
		start = 0,
		target = 0,
		info = TweenInfo.new(1.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
	})

	useEffect(function()
		if not visible then
			return
		end

		local flag = true

		local thread = task.spawn(function()
			while flag do
				v3({ start = 0, target = 360 })

				task.wait(1.6)
			end
		end)

		local thread2 = task.spawn(function()
			if not ellipsis then
				return
			end

			while flag do
				for i = 1, 3 do
					v2(("."):rep(i))
					task.wait(0.5)
				end
			end
		end)

		return function()
			flag = false
			task.cancel(thread2)
			task.cancel(thread)
		end
	end, { visible, ellipsis })

	return createElement("Frame", {
		Active = visible,
		Visible = visible,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.25,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1)
	}, {
		uIPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 20),
			PaddingLeft = UDim.new(0, 20),
			PaddingRight = UDim.new(0, 20),
			PaddingTop = UDim.new(0, 20)
		}),
		contentContainer = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1)
		}, {
			uIScale = createElement("UIScale"),
			imageLabelContainer = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				LayoutOrder = 1,
				Size = UDim2.fromOffset(80, 80)
			}, {
				imageLabel = createElement("ImageLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Image = "rbxasset://textures/loading/robloxTilt.png",
					Size = UDim2.fromScale(1, 1),
					Rotation = rotation
				})
			}),
			labelContainer = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				LayoutOrder = 2,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 0, 0, 80)
			}, {
				titleLabel = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					FontFace = Font.new(
						"rbxasset://fonts/families/SourceSansPro.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					LayoutOrder = 1,
					Position = UDim2.fromScale(0.5, 0),
					Size = UDim2.fromScale(2, 0.6),
					Text = v:map(function(p)
						return `{title}{p}`
					end),
					TextColor3 = Color3.fromRGB(229, 229, 229),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true
				}),
				subtitleLabel = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					FontFace = Font.new(
						"rbxasset://fonts/families/SourceSansPro.json",
						Enum.FontWeight.Light,
						Enum.FontStyle.Normal
					),
					LayoutOrder = 2,
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.fromScale(1, 0.3),
					Text = subText,
					TextColor3 = Color3.fromRGB(229, 229, 229),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true
				}),
				uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
					AspectRatio = 5
				})
			}),
			uIListLayout = createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 20),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			})
		})
	})
end

return React.memo(SoftShutdown)