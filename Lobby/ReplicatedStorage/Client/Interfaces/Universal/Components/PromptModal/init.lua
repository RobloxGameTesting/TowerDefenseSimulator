local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement
local Event = React.Event
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local function darken(color: Color3, p: number) -- 2 equivalent calls inferred from this helper
	return color:Lerp(Color3.new(), p)
end

local function getText(value: string?) -- 3 equivalent calls inferred from this helper
	return value or ""
end

local function PromptButton(props)
	local state, setState = useState(false)
	local state2, setState2 = useState(false)
	local v = useRef(false)
	local scale, v2 = useSpring(1, 0.6, 50, true)

	local visible = props.visible ~= false
	local color = props.color or Color3.fromRGB(150, 150, 150)
	local visible2

	if props.text == nil then
		visible2 = false
	else
		visible2 = props.text ~= ""
	end

	local icon = props.icon

	useEffect(function()
		if state2 then
			v2(0.9)
		elseif state then
			v2(1.1)
		else
			v2(1)
		end
	end, { state, state2 })

	local v3 = {
		Name = props.name or "Button",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		Position = UDim2.new(0, 0, 1, 40),
		Size = props.size or UDim2.fromOffset(200, 60),
		Visible = visible
	}

	local v4 = {
		["Name"] = nil,
		["Name"] = nil,
		["Name"] = nil,
		["Name"] = nil,
		["Name"] = nil,
		["Name"] = nil,
		["Name"] = nil,
		["Name"] = nil,
		["Name"] = nil,
		["Name"] = nil,
		["Name"] = nil,
		["Name"] = nil,
		["Name"] = nil,
		["Name"] = nil,
		Name = "Button",
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutoButtonColor = false
	}
	local backgroundColor

	if visible2 then
		backgroundColor = Color3.fromRGB(255, 255, 255)
	else
		backgroundColor = color
	end

	v4.BackgroundColor3 = backgroundColor
	v4.BackgroundTransparency = visible2 and 1 or 0
	v4.BorderSizePixel = 0
	v4.Image = "rbxassetid://8429088937"
	local imageColor

	if state then
		imageColor = darken(color, 0.4) -- inferred equivalent call
	else
		imageColor = color
	end

	v4.ImageColor3 = imageColor
	v4.ImageTransparency = visible2 and 0 or 1
	v4.Position = UDim2.fromScale(0.5, 0.5)
	v4.ScaleType = Enum.ScaleType.Slice
	v4.Selectable = visible
	v4.Size = UDim2.fromScale(1, 1)
	v4.SliceCenter = Rect.new(8, 8, 152, 32)

	v4[Event.MouseButton1Down] = function()
		v.current = true
		setState2(true)
	end

	v4[Event.MouseButton1Up] = function()
		local current = v.current
		v.current = false
		setState2(false)

		if not current then
			return
		end

		if props.playClick then
			props.playClick()
		end

		if props.onClick then
			props.onClick()
		end
	end

	v4[Event.MouseEnter] = function()
		setState(true)
	end

	v4[Event.MouseLeave] = function()
		v.current = false
		setState(false)
		setState2(false)
	end

	v4[Event.Activated] = function(_, p)
		local userInputType = p and p.UserInputType
		local v5 = userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch

		if not userInputType or v5 then
			return
		end

		if props.playClick then
			props.playClick()
		end

		if props.onClick then
			props.onClick()
		end
	end
	local children = {
		UIScale = createElement("UIScale", { Scale = scale }),
		UICorner = createElement("UICorner", {
			CornerRadius = UDim.new(0, visible2 and 0 or 6)
		}),
		UIStroke = 0,
		UIListLayout = 0,
		Icon = 0,
		Value = 0
	}

	local v5 = {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = 0,
		Thickness = 0,
		Transparency = 0
	}

	if state then
		color = darken(color, 0.4) -- inferred equivalent call
	end

	v5.Color = color
	v5.Thickness = visible2 and 0 or 2
	v5.Transparency = visible2 and 1 or 0.5
	children.UIStroke = createElement("UIStroke", v5)

	children.UIListLayout = createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center
	})

	children.Icon = createElement("ImageLabel", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Image = icon or "",
		ImageTransparency = 0,
		LayoutOrder = 1,
		Size = UDim2.fromScale(0.7, 0.7),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Visible = icon ~= nil and icon ~= ""
	})

	local value = {
		Name = "Value",
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		LayoutOrder = 3,
		Position = UDim2.fromScale(0.625, 0.5),
		RichText = props.richText,
		Size = UDim2.fromScale(0, 0.5),
		Text = getText(props.text), -- inferred equivalent call
		TextColor3 = props.textColor or Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextTransparency = 0,
		TextXAlignment = 0,
		Visible = 0
	}
	local textXAlignment

	if icon == nil or icon == "" then
		textXAlignment = Enum.TextXAlignment.Center
	else
		textXAlignment = Enum.TextXAlignment.Left
	end

	value.TextXAlignment = textXAlignment

	value.Visible = visible2
	children.Value = createElement("TextLabel", value, {
		UIStroke = createElement("UIStroke", {
			Color = props.textStrokeColor or Color3.new(),
			LineJoinMode = Enum.LineJoinMode.Miter,
			Thickness = 2,
			Transparency = props.textStrokeTransparency or 0
		})
	})
	return createElement("Frame", v3, {
		Button = createElement("ImageButton", v4, children)
	})
end

local function PromptStat(props)
	return createElement("Frame", {
		Name = props.name or "Stat",
		AnchorPoint = props.anchorPoint,
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.8,
		LayoutOrder = props.layoutOrder,
		Position = props.position or UDim2.new(0.5, 0, 1, -94),
		Size = props.size or UDim2.fromOffset(0, 30)
	}, {
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		Icon = createElement("ImageLabel", {
			Name = "Icon",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = props.icon or "",
			Position = UDim2.new(0, 16, 0.5, 0),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(24, 24),
			SizeConstraint = Enum.SizeConstraint.RelativeYY
		}),
		Value = createElement("TextLabel", {
			Name = "Value",
			AnchorPoint = Vector2.new(0, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(0, 0.5),
			Text = props.value or "",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 20,
			TextWrapped = true
		}, {
			UIPadding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 34),
				PaddingRight = UDim.new(0, 8)
			})
		})
	})
end

local function getMaxButtonWidth(actions)
	local maxValue = 0

	for _, item in ipairs(actions) do
		local size = item.size
		maxValue = math.max(maxValue, not size and 160 or size.X.Offset)
	end

	return maxValue
end

local function createPrompt(props)
	local stats = props.stats or {}
	local actions = props.actions or {}

	local maxButtonWidth = getMaxButtonWidth(actions)
	local children = {}
	local children2 = {}

	for i, stat in ipairs(stats) do
		children[stat.key or `stat{i}`] = createElement(PromptStat, stat)
	end

	for i, action in ipairs(actions) do
		local key = action.key or `button{i}`

		if action.size ~= nil then
			children2[key] = createElement(PromptButton, {
				color = action.color,
				icon = action.icon,
				layoutOrder = action.layoutOrder or i,
				name = action.name or key,
				onClick = action.onClick,
				playClick = props.playClick,
				richText = action.richText,
				size = action.size,
				text = action.text,
				textColor = action.textColor,
				textStrokeColor = action.textStrokeColor,
				textStrokeTransparency = action.textStrokeTransparency,
				visible = action.visible
			})
		else
			children2[key] = createElement("Frame", {
				Name = action.name or key,
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				LayoutOrder = action.layoutOrder or i,
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromOffset(maxButtonWidth, 44),
				Visible = action.visible ~= false
			}, {
				UIListLayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left
				}),
				Button = createElement(PromptButton, {
					color = action.color,
					icon = action.icon,
					layoutOrder = 1,
					name = "Button",
					onClick = action.onClick,
					playClick = props.playClick,
					richText = action.richText,
					size = UDim2.fromOffset(160, 44),
					text = action.text,
					textColor = action.textColor,
					textStrokeColor = action.textStrokeColor,
					textStrokeTransparency = action.textStrokeTransparency,
					visible = true
				})
			})
		end
	end

	return createElement("Frame", {
		Name = "Prompt",
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		Position = props.position or UDim2.fromScale(0.5, 0.5),
		Size = props.size or UDim2.fromOffset(0, 80),
		Visible = props.visible ~= false,
		ZIndex = 2
	}, {
		UIScale = createElement("UIScale", {
			Scale = props.scale or 1
		}),
		Background = createElement("Frame", {
			Name = "Background",
			BackgroundColor3 = Color3.fromRGB(36, 36, 36),
			BackgroundTransparency = 0.05,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0
		}, {
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) })
		}),
		Content = createElement("Frame", {
			Name = "Content",
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0, 1),
			ZIndex = 1
		}, {
			UIListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 16),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			UIPadding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, 8)
			}),
			Icon = createElement("ImageLabel", {
				Name = "Icon",
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				Image = props.icon or "",
				LayoutOrder = 0,
				Position = UDim2.new(0.5, 0, 0, 32),
				Size = UDim2.fromOffset(64, 64),
				Visible = props.icon ~= nil and props.icon ~= ""
			}),
			Subject = createElement("TextLabel", {
				Name = "Subject",
				AnchorPoint = Vector2.new(0.5, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/SourceSansPro.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				LayoutOrder = 1,
				Position = UDim2.new(0.5, 0, 0, 114),
				RichText = true,
				Size = UDim2.fromOffset(0, 20),
				Text = getText(props.subject), -- inferred equivalent call
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 34,
				Visible = props.subject ~= nil
			}, {
				UIPadding = createElement("UIPadding", {
					PaddingBottom = UDim.new(0, 16),
					PaddingLeft = UDim.new(0, 8),
					PaddingRight = UDim.new(0, 8),
					PaddingTop = UDim.new(0, 16)
				}),
				UIStroke = createElement("UIStroke", {
					Color = Color3.new(),
					Thickness = 3,
					Transparency = 0.8
				})
			}),
			Description = createElement("TextLabel", {
				Name = "Description",
				AnchorPoint = Vector2.new(0.5, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/SourceSansPro.json",
					Enum.FontWeight.SemiBold,
					Enum.FontStyle.Normal
				),
				LayoutOrder = 2,
				Position = UDim2.new(0.5, 0, 0, 144),
				RichText = true,
				Size = UDim2.fromOffset(280, 0),
				Text = getText(props.description), -- inferred equivalent call
				TextColor3 = Color3.fromRGB(163, 163, 163),
				TextSize = 20,
				TextWrapped = true,
				Visible = props.description ~= nil
			}),
			Body = props.body and createElement("Frame", {
				Name = "Body",
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				LayoutOrder = 3,
				Size = UDim2.fromScale(0, 0)
			}, { Content = props.body }),
			Stats = createElement("Frame", {
				Name = "Stats",
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				LayoutOrder = 4,
				Size = UDim2.fromScale(0, 0),
				Visible = next(children) ~= nil
			}, {
				UIListLayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				Stats = createElement(React.Fragment, nil, children)
			}),
			Buttons = createElement("Frame", {
				Name = "Buttons",
				AnchorPoint = Vector2.new(0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				LayoutOrder = 5,
				Size = UDim2.fromScale(0, 0),
				Visible = next(children2) ~= nil
			}, {
				UIListLayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				UIPadding = createElement("UIPadding", { PaddingBottom = UDim.new(0, -8) }),
				Buttons = createElement(React.Fragment, nil, children2)
			})
		}),
		DropShadow = createElement("ImageLabel", {
			Name = "DropShadow",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://9239716855",
			ImageTransparency = 0.2,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 14, 1, 14),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = -1
		})
	})
end

local function PromptModal(p)
	if p.visible == false then
		return nil
	end

	local prompt = createPrompt(p)

	if p.noBackground then
		return prompt
	end

	return createElement("Frame", {
		Name = "Background",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(2, 2),
		ZIndex = 0
	}, {
		UIGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new()),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(45, 0, 0))
			}),
			Rotation = 90
		}),
		InputSink = createElement("TextButton", {
			Name = "InputSink",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			Text = ""
		}),
		Prompt = prompt
	})
end

return PromptModal