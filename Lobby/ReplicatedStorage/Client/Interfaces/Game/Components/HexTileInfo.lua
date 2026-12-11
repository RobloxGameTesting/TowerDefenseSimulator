local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Shared.UI.Comma)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Skills = require(ReplicatedStorage.Shared.Data.Skills)

local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)
local useAtomBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtomBinding)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useSpring = ReactFlow.useSpring
local useState = React.useState

local function PurchaseFrame(props)
	local state, setState = useState(0)
	local state2, setState2 = useState(0)

	local skillPriceNumber = props.skillPriceNumber
	local skillPointCost = props.skillPointCost
	local userSkillPoints = props.userSkillPoints

	useReactBindings(function(p, p2)
		setState(p)
		setState2(p2)
	end, { skillPointCost, skillPriceNumber })

	local v = {}

	if userSkillPoints > 0 then
		if state <= userSkillPoints then
			v.SkillPoints = state
			state2 = 0
		else
			v.SkillPoints = userSkillPoints
			state2 = state - userSkillPoints
		end
	end

	if state2 > 0 then
		v.Coins = state2
	end

	local udim = userSkillPoints == 0 and UDim2.fromScale(0.5, 1.5)
		or state2 == 0 and UDim2.fromScale(0.5, 1.5)
		or UDim2.fromScale(0.75, 1.5)

	return React.createElement("Frame", { Size = udim, BackgroundTransparency = 1 }, {
		list = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10)
		})
	}, tbl.reduce(v, function(p, p2, p3)
		p[p3] = React.createElement(
			"Frame",
			{
				Size = UDim2.fromScale(0, 1),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1
			},
			{
				list = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 2)
				}),
				icon = React.createElement("ImageLabel", {
					Image = Icons[p3] or Icons.Coins,
					Size = UDim2.fromScale(0.8, 0.8),
					SizeConstraint = Enum.SizeConstraint.RelativeYY,
					Position = UDim2.fromScale(0, 0),
					BackgroundTransparency = 1,
					LayoutOrder = 0
				}),
				text = React.createElement("TextLabel", {
					Text = Comma((math.floor(p2))),
					Size = UDim2.fromScale(0, 0.5),
					AutomaticSize = Enum.AutomaticSize.X,
					Position = UDim2.fromScale(0.5, 0),
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					BackgroundTransparency = 1,
					LayoutOrder = 1
				})
			}
		)

		return p
	end, {}))
end

local function ResearchProgressBar(p)
	local v = math.clamp(p.Progress or 0, 0, 1)
	local v2 = v > 0
	local children = {}

	for i = 1, 5 do
		children[`Marker{i}`] = React.createElement("Frame", {
			Size = UDim2.fromScale(0.012, 1),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.62,
			BorderSizePixel = 0,
			LayoutOrder = i,
			ZIndex = 8
		})
	end

	return React.createElement("Frame", {
		Size = UDim2.fromScale(0.56, 0.052),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.84),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 3
	}, {
		CornerRadius = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		Gradient = React.createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(86, 64, 37)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 18, 13))
			}),
			Rotation = 90
		}),
		Stroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(18, 13, 8),
			Thickness = 5,
			Transparency = 0.12
		}),
		Fill = React.createElement("ImageLabel", {
			Size = UDim2.fromScale(v, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "rbxassetid://76876230251877",
			ScaleType = Enum.ScaleType.Stretch,
			ZIndex = 5
		}, {
			CornerRadius = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Gradient = React.createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 122, 18)),
					ColorSequenceKeypoint.new(0.58, Color3.fromRGB(255, 174, 38)),
					ColorSequenceKeypoint.new(0.9, Color3.fromRGB(255, 232, 144)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
				})
			})
		}),
		Cap = v2 and React.createElement("Frame", {
			Size = UDim2.fromScale(0.035, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(math.clamp(v, 0.025, 0.985), 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 244, 179),
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ZIndex = 7
		}, {
			Gradient = React.createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}),
		Markers = React.createElement(
			"Frame",
			{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 8 },
			{
				ListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center
				}),
				React.createElement(React.Fragment, nil, children)
			}
		)
	})
end

local function TileSurfaceUI(props)
	local v = useAtom(props.Level)
	local v2 = useAtom(props.IsHovering)
	local v3 = useAtom(props.Price)
	local visible = useAtom(props.IsLocked)
	local v4 = useAtom(props.SkillCap)
	local v5 = useAtom(props.LevelsNeeded)
	local visible2 = useAtom(props.IsMaxedOut)

	local v6 = useCache("Values.Coins", 0)
	local userSkillPoints = useCache("Values.SkillCredits", 0)

	local skillPointCost = useAtomBinding(props.SkillPointCost)
	local skillPriceNumber = useAtomBinding(props.SkillPriceNumber)

	local skillData = props.SkillData or Skills.nodes[props.SkillEnum] or {}
	local v7 = props.Mode == "Research"
	local v8 = v7 and visible
	local previousNodeLevel = skillData.previousNodeLevel or 1
	local v9 = props.RequiredTowerLevel or skillData.requiredTowerLevel

	if typeof(v9) ~= "number" then
		v9 = previousNodeLevel
	end

	local progress = math.clamp(v5, 0, 1)

	local coinColor, v10 = useSpring({
		start = Color3.fromRGB(255, 243, 68),
		speed = 20,
		damper = 1
	})

	local imageTransparency, v11 = useSpring({
		start = v2 and 0 or 1,
		speed = 20,
		damper = 1
	})

	local offset, v12 = useSpring({ start = Vector2.new(0, 0.5), speed = 20, damper = 1 })
	local position, v13 = useSpring({ start = UDim2.fromScale(0.5, 0.5), speed = 20, damper = 1 })

	local state, setState = React.useState(false)

	React.useEffect(function()
		v11({
			target = v2 and 0 or 1
		})
	end, { v2 })
	React.useEffect(function()
		v10({
			target = v3 <= v6 and Color3.fromRGB(255, 243, 68) or Color3.fromRGB(255, 0, 0)
		})
	end, { v6, v3 })
	React.useEffect(function()
		setState(v == 0)

		if v == 0 then
			v13({ target = UDim2.fromScale(0.5, 0.425) })
		else
			v13({ target = UDim2.fromScale(0.5, 0.5) })
		end
	end, { v })
	React.useEffect(function()
		local v14 = v7 and 1 or previousNodeLevel
		local v15 = 0.5 - math.clamp(v5, 0, v14) / v14
		v12({ target = Vector2.new(0, v15) })
	end, { v7, v5, previousNodeLevel })

	local createElement = React.createElement
	local v14 = { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Rotation = 90 }

	local createElement2 = React.createElement
	local v15 = {
		Size = UDim2.fromScale(0.9, 0.3),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = visible2 and UDim2.fromScale(0.5, 0.85) or UDim2.fromScale(0.5, 0.775),
		BackgroundTransparency = 1,
		TextColor3 = 0,
		TextScaled = false,
		TextSize = 100,
		TextWrapped = true,
		Visible = 0,
		TextYAlignment = 0,
		FontFace = 0,
		Text = 0,
		ZIndex = 2
	}
	local textColor

	if v8 then
		textColor = Color3.fromRGB(165, 165, 165)
	else
		textColor = Color3.fromRGB(255, 255, 255)
	end

	v15.TextColor3 = textColor

	v15.Visible = not visible or v7
	v15.TextYAlignment = Enum.TextYAlignment.Bottom
	v15.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

	v15.Text = props.Text or skillData.displayName or "Extreme Conditioning"
	local children = {
		SkillName = createElement2("TextLabel", v15, {
			UIStroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(25, 25, 25),
				Thickness = 10,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Transparency = 0
			})
		}),
		SkillLevel = 0,
		PurchaseFrame = 0,
		ResearchProgress = 0,
		InnerGlow = 0,
		MaxedGlow = 0,
		SkillIcon = 0,
		LockedIcon = 0,
		BackgroundImage = 0,
		FillImage = 0
	}

	local createElement3 = React.createElement
	local v16 = {
		Size = UDim2.fromScale(1, 0.09),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.125),
		BackgroundTransparency = 1,
		TextColor3 = 0,
		TextScaled = false,
		TextSize = 90,
		FontFace = 0,
		Text = 0,
		Visible = 0,
		ZIndex = 2
	}
	local textColor2

	if v8 then
		textColor2 = Color3.fromRGB(255, 171, 61)
	else
		textColor2 = Color3.fromRGB(255, 255, 255)
	end

	v16.TextColor3 = textColor2

	v16.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
	local text

	if v7 then
		text = visible2 and "UNLOCKED" or `Lv. {v9}`
	else
		text = visible2 and "MAX [" .. v .. "]" or v .. "/" .. v4
	end

	v16.Text = text
	local visible3

	if v7 then
		visible3 = true
	elseif visible == false then
		visible3 = state == false
	else
		visible3 = false
	end

	v16.Visible = visible3
	children.SkillLevel = createElement3("TextLabel", v16, {
		UIStroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(25, 25, 25),
			Thickness = 10,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			Transparency = 0
		})
	})

	children.PurchaseFrame = not v7 and not visible2 and React.createElement("Frame", {
		Size = UDim2.fromScale(1, 0.09),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.89),
		BackgroundTransparency = 1,
		Visible = not visible,
		ZIndex = 2
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0.025, 0)
		}),
		PurchaseFrame = React.createElement(PurchaseFrame, {
			skillPriceNumber = skillPriceNumber,
			skillPointCost = skillPointCost,
			userSkillPoints = userSkillPoints,
			Background = props.Background,
			coinColor = coinColor
		})
	})
	local researchProgress

	if v7 then
		if visible then
			if v9 > 0 then
				researchProgress = React.createElement(ResearchProgressBar, { Progress = progress })
			else
				researchProgress = false
			end
		else
			researchProgress = visible
		end
	else
		researchProgress = v7
	end

	children.ResearchProgress = researchProgress

	children.InnerGlow = React.createElement("ImageLabel", {
		Size = UDim2.fromScale(1.1, 1.1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://82471154511192",
		ImageTransparency = imageTransparency,
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 5
	}, {
		AspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = 0.88
		})
	})

	children.MaxedGlow = React.createElement("ImageLabel", {
		Size = UDim2.fromScale(1.1, 1.1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://82471154511192",
		ImageTransparency = 0,
		ImageColor3 = Color3.fromRGB(255, 245, 155),
		ScaleType = Enum.ScaleType.Crop,
		Visible = visible2,
		ZIndex = 4
	}, {
		AspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = 0.88
		})
	})

	local createElement4 = React.createElement
	local size

	if v7 then
		size = UDim2.fromScale(0.85, 0.85)
	else
		size = UDim2.fromScale(1, 1)
	end

	local v17 = {
		Size = size,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		BackgroundTransparency = 1,
		Image = 0,
		ImageColor3 = 0,
		ImageTransparency = 0,
		Visible = 0,
		ScaleType = 0,
		ZIndex = 1
	}
	local image

	if typeof(skillData.icon) == "number" then
		image = `rbxassetid://{skillData.icon}`
	else
		image = skillData.icon or Icons.QuestionMark
	end

	v17.Image = image
	local imageColor

	if v8 then
		imageColor = Color3.fromRGB(135, 135, 135)
	else
		imageColor = Color3.fromRGB(255, 255, 255)
	end

	v17.ImageColor3 = imageColor

	v17.ImageTransparency = v8 and 0.55 or 0
	v17.Visible = not visible or v7
	v17.ScaleType = Enum.ScaleType.Crop
	children.SkillIcon = createElement4("ImageLabel", v17, {
		AspectRatioConstraint = React.createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
		CornerRadius = v7 and React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
	})

	children.LockedIcon = React.createElement("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://128309542125994",
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ScaleType = Enum.ScaleType.Crop,
		Visible = visible and not v7,
		ZIndex = 1
	}, {
		AspectRatioConstraint = React.createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
	})

	local createElement5 = React.createElement
	local v18 = {
		Size = UDim2.fromScale(1.1, 1.1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = visible == false and state == false and props.Background or "rbxassetid://140238974525975",
		ImageColor3 = 0,
		ScaleType = 0,
		ZIndex = -5
	}
	local imageColor2

	if v8 then
		imageColor2 = Color3.fromRGB(85, 85, 85)
	else
		imageColor2 = Color3.fromRGB(255, 255, 255)
	end

	v18.ImageColor3 = imageColor2

	v18.ScaleType = Enum.ScaleType.Crop
	children.BackgroundImage = createElement5("ImageLabel", v18, {
		AspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = 0.88
		})
	})

	children.FillImage = React.createElement("ImageLabel", {
		Size = UDim2.fromScale(1.1, 1.1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://110108164854855",
		ImageTransparency = 0.75,
		Visible = visible,
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 0
	}, {
		AspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = 0.88
		}),
		UIGradient = React.createElement("UIGradient", {
			Rotation = -90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.51, 1),
				NumberSequenceKeypoint.new(1, 1)
			}),
			Offset = offset
		})
	})
	return createElement("Frame", v14, children)
end

return TileSurfaceUI