local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local memo = React.memo
local createElement = React.createElement

local function VideoButton(props)
	local scale, v = useSpring(1, 0.6, 40, true)
	local state, setState = React.useState(false)
	local v2 = useSound("Click")

	React.useEffect(function()
		if props.state == "claim" then
			if state then
				v(1.1)
			else
				v(1)
			end
		else
			v(1)
			setState(false)
		end
	end, { state, props.state })

	local v3 = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = props.Size or UDim2.fromOffset(200, 200),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		Visible = true
	}

	local v4 = {
		uiStroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Thickness = 1
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) }),
		uIScale = createElement("UIScale", { Scale = scale }),
		imageLabel = createElement("ImageLabel", {
			Image = "rbxassetid://128891223142774",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(-0.2, -0.2),
			Size = UDim2.fromScale(0.5, 0.5)
		}),
		button = 0
	}

	local v5 = {
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		LayoutOrder = props.LayoutOrder,
		Text = "",
		[React.Event.MouseEnter] = function()
			if props.state ~= "claim" then
				return
			end

			setState(true)
		end,
		[React.Event.MouseLeave] = function()
			if props.state ~= "claim" then
				return
			end

			setState(false)
		end,
		[React.Event.Activated] = function()
			if props.state ~= "claim" then
				return
			end

			v(0.85)
			v2()

			task.spawn(props.onActivated)

			task.delay(0.03, function()
				v(1.1)
			end)
		end
	}
	local children = {
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.052, 0) }),
		UIStroke = 0,
		image = 0,
		glow = 0,
		Check = 0,
		AdVideoButton = 0
	}

	local v6 = { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = 0, Thickness = 3 }
	local color

	if props.state == "claim" then
		color = Color3.fromRGB(62, 244, 69)
	else
		color = Color3.fromRGB(146, 146, 146)
	end

	v6.Color = color
	children.UIStroke = createElement("UIStroke", v6)

	children.image = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Image = props.image,
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		Active = false,
		Selectable = false,
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1
	})

	children.glow = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = "rbxassetid://102274897797890",
		ImageColor3 = Color3.fromRGB(146, 146, 146)
	})
	local check

	if props.state == "claimed" then
		check = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.603, 0.603),
			BackgroundTransparency = 1,
			Image = "rbxassetid://15303988233",
			ImageColor3 = Color3.fromRGB(255, 255, 255)
		})
	end

	children.Check = check
	local adVideoButton

	if props.state ~= "claimed" then
		local v7 = {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = 0,
			Position = 0,
			Size = 0,
			BorderSizePixel = 0
		}
		local backgroundColor

		if props.state == "locked" then
			backgroundColor = Color3.fromRGB(146, 146, 146)
		else
			backgroundColor = Color3.fromRGB(80, 255, 86)
		end

		v7.BackgroundColor3 = backgroundColor

		v7.Position = UDim2.fromScale(0.5, 1)
		v7.Size = UDim2.fromScale(1, 0.25)

		local children2 = {
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.062, 0) }),
			UIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
				}),
				Rotation = 90
			}),
			UIStroke = 0,
			TextLabel = 0
		}
		local color2

		if props.state == "claim" then
			color2 = Color3.fromRGB(62, 244, 69)
		else
			color2 = Color3.fromRGB(146, 146, 146)
		end

		children2.UIStroke = createElement("UIStroke", { Color = color2, Thickness = 2 })

		children2.TextLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
			Text = props.state == "locked" and "LOCKED" or "CLAIM",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.7, 0.81),
			Position = UDim2.fromScale(0.5, 0.5)
		}, {
			UIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(52, 52, 52),
				Thickness = 2
			})
		})
		adVideoButton = createElement("Frame", v7, children2)
	end

	children.AdVideoButton = adVideoButton
	v4.button = createElement("TextButton", v5, children)
	return createElement("Frame", v3, v4)
end

return memo(VideoButton)