local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = require(ReplicatedStorage.Client.Interfaces.Components.Loader)
local NewMaps = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewMaps)
local React = require(ReplicatedStorage.Shared.UI.React)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local createElement = React.createElement

local function MissionMap(props)
	local completed = props.completed
	local clicked = props.clicked
	local loading = props.loading
	local tooltip = props.tooltip
	local disabled = props.disabled or loading

	local name = props.name
	local filterMapName = props.filterMapName

	local v = useSound("Click")

	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)

	local thickness, v2 = useTween(0, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), true, true)
	local scale, v3 = useSpring(1, 0.6, 40, true)
	local color, v4 = useTween(
		Color3.fromRGB(0, 0, 0),
		TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		true,
		true
	)

	React.useEffect(function()
		if state2 then
			v3(0.9)
		elseif state then
			v3(1.1)
		else
			v3(1)
		end

		if state then
			v4(Color3.fromRGB(255, 255, 255))
			v2(3)
		else
			v4(Color3.fromRGB(0, 0, 0))
			v2(2)
		end
	end, { state2, state })

	local newMaps = NewMaps(name)

	if not newMaps then
		return nil
	end

	local text

	if newMaps then
		text = newMaps.DisplayName or name
	else
		text = name
	end

	local v5 = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = props.Size or UDim2.fromOffset(200, 200),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder
	}
	local v6 = {
		tooltip = tooltip and createElement(Tooltip, {
			Name = `Mission {name}`,
			Header = tooltip.header,
			Subject = tooltip.subject
		}),
		button = 0
	}

	local v7 = {
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		LayoutOrder = props.LayoutOrder,
		Text = "",
		[React.Event.MouseButton1Down] = function()
			setState2(true)
		end,
		[React.Event.MouseButton1Up] = function()
			setState2(false)
			v()

			if not disabled and clicked then
				clicked()
			end
		end,
		[React.Event.MouseEnter] = function()
			setState(true)
		end,
		[React.Event.MouseLeave] = function()
			setState(false)
		end
	}
	local v8 = {
		uIScale = createElement("UIScale", { Scale = scale }),
		image = 0
	}

	local v9 = {
		Image = `rbxassetid://{newMaps.ImageID}`,
		ImageColor3 = disabled and Color3.new(0.2, 0.2, 0.2) or Color3.fromRGB(255, 255, 255),
		Active = false,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Selectable = false,
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop
	}
	local children = {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) }),
		uIStroke = createElement("UIStroke", { Color = color, Thickness = thickness }),
		lock = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(0.55, 0, 0.55, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundTransparency = 1,
			ImageTransparency = 0,
			ScaleType = Enum.ScaleType.Fit,
			Image = "rbxassetid://1197061307",
			Visible = not loading and disabled,
			ZIndex = 10
		}),
		loader = loading and createElement(Loader, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(0.55, 0, 0.55, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundTransparency = 1,
			Visible = true,
			ZIndex = 10
		}),
		mapTitle = 0,
		mission = 0,
		completed = 0
	}

	local v10 = {
		FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
		Text = 0,
		TextColor3 = 0,
		TextScaled = true,
		TextSize = 14,
		TextWrapped = true,
		AnchorPoint = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 1,
		BorderColor3 = 0,
		BorderSizePixel = 0,
		Position = 0,
		Size = 0
	}

	if name and filterMapName then
		text = filterMapName(text)
	end

	v10.Text = text
	v10.TextColor3 = Color3.fromRGB(255, 255, 255)

	v10.AnchorPoint = Vector2.new(0, 1)
	v10.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	v10.BorderColor3 = Color3.fromRGB(0, 0, 0)

	v10.Position = UDim2.fromScale(0, 0.98)
	v10.Size = UDim2.fromScale(1, 0.11)
	children.mapTitle = createElement("TextLabel", v10, {
		uIStroke1 = createElement("UIStroke", { Thickness = 2, Transparency = 0.7 })
	})

	children.mission = createElement("TextLabel", {
		FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Text = props.title or "Mission",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextSize = 14,
		TextWrapped = true,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 0.01),
		Size = UDim2.fromScale(1, 0.15)
	}, {
		uIStroke2 = createElement("UIStroke", { Thickness = 2, Transparency = 0.7 })
	})

	children.completed = createElement("Frame", {
		Active = true,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.4,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Visible = completed == true,
		ZIndex = 100
	}, {
		imageLabel = createElement("ImageLabel", {
			Image = "rbxassetid://12289762618",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.5, 0.5)
		}),
		uICorner1 = createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) })
	})
	v8.image = createElement("ImageLabel", v9, children)
	v6.button = createElement("TextButton", v7, v8)
	return createElement("Frame", v5, v6)
end

return MissionMap