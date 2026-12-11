local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Shared.UI.Comma)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local MultiGlowButton = require(ReplicatedStorage.Client.Interfaces.Components.MultiGlowButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Skills = require(ReplicatedStorage.Shared.Data.Skills)
local TowerUpgradeStats = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.Components.TowerUpgradeStats)

local WorldCursor = require(ReplicatedStorage.Client.Controllers.Lobby.SkillTreeController.WorldCursor)

local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useSpring = ReactFlow.useSpring
local useBinding = React.useBinding
local useEffect = React.useEffect
local useState = React.useState

local Event = React.Event

local function PurchaseButton(props)
	local state, setState = useState(0)
	local state2, setState2 = useState(0)

	local skillPriceNumber = props.skillPriceNumber
	local skillPointCost = props.skillPointCost
	local userSkillPoints = props.userSkillPoints or 0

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

	local udim = userSkillPoints == 0 and UDim2.fromScale(0.5, 0.1)
		or state2 == 0 and UDim2.fromScale(0.5, 0.1)
		or UDim2.fromScale(0.75, 0.1)

	return React.createElement(MultiGlowButton, {
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Size = udim,
		clicked = props.clicked,
		color = props.coinColor,
		icon = Icons.Coins,
		padding = UDim.new(0.05, 0)
	}, {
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

local function SkillInfo(props)
	local skillEnum = props.SkillEnum
	local skillData = props.SkillData or skillEnum and Skills.nodes[skillEnum]
	local skillComparison = props.SkillComparison
	local skillPriceNumber = props.SkillPriceNumber
	local skillDescription = props.SkillDescription
	local maxedOut = props.MaxedOut
	local v = props.Mode == "Research" or skillData and skillData.mode == "Research"
	local upgradeStats = props.UpgradeStats or skillData and skillData.upgradeStats or {}
	local v2

	if v then
		if typeof(upgradeStats) == "table" then
			v2 = #upgradeStats > 0
		else
			v2 = false
		end
	else
		v2 = v
	end

	local skillPoints = math.floor(props.SkillPoints or 0)
	local skillPointCost = props.SkillPointCost

	local v3 = useCache("Values.Coins", 0)
	local visible = useBinding(true)

	local coinColor, v4 = useSpring({
		start = Color3.fromRGB(255, 255, 255),
		speed = 20,
		damper = 1
	})

	useReactBindings(function(p)
		v4({
			target = v3 >= math.max(0, p - skillPoints) and Color3.fromRGB(46, 252, 80) or Color3.fromRGB(255, 0, 0)
		})
	end, { skillPriceNumber }, { v3, skillPoints })

	useEffect(function()
		v4({
			target = v3 >= math.max(0, skillPriceNumber:getValue() - skillPoints) and Color3.fromRGB(46, 252, 80) or Color3.fromRGB(255, 0, 0)
		})
	end, { v3, skillPoints })

	local createElement = React.createElement
	local v5 = {
		[Event.MouseEnter] = function()
			WorldCursor:PauseInput(true)
		end,
		[Event.MouseLeave] = function()
			WorldCursor:ResumeInput()
		end,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = props.Position or UDim2.fromScale(0.1, 0.5)
	}
	local udim

	if v2 then
		udim = UDim2.new(0.245, 64, 0.255, 112)
	elseif v then
		udim = UDim2.new(0.225, 40, 0.2, 50)
	else
		udim = UDim2.new(0.225, 40, 0.225, 80)
	end

	v5.Size = udim

	v5.BorderSizePixel = 0
	v5.BackgroundTransparency = 0.1
	v5.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
	v5.ZIndex = 100
	local children = {
		AspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = v2 and 150 / 255 or v and 5 / 7 or 0.625
		}),
		Scale = React.createElement("UIScale", { Scale = props.Scale }),
		Stroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 2,
			Transparency = 0.8,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			LineJoinMode = Enum.LineJoinMode.Round
		}),
		CornerRadius = React.createElement("UICorner", { CornerRadius = UDim.new(0.04, 0) }),
		SkillName = React.createElement("TextLabel", {
			Text = skillData and skillData.displayName or "NO NAME",
			AnchorPoint = Vector2.new(0.5, 0),
			Size = UDim2.fromScale(0.9, 0.075),
			Position = UDim2.fromScale(0.5, 0.05),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			BackgroundTransparency = 1
		}, {
			Stroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				Thickness = 2,
				Transparency = 0.25
			})
		}),
		DividerFrame = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.15),
			Size = UDim2.fromScale(0.8, 0.002),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderSizePixel = 0
		}, {
			Gradient = React.createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}),
		SkillImage = 0,
		SkillDescription = 0,
		ResearchStats = 0,
		SkillComparison = 0,
		PurchaseButton = 0,
		PointerImage = 0,
		DropShadow = 0
	}

	local createElement2 = React.createElement
	local image

	if skillData and typeof(skillData.icon) == "number" then
		image = `rbxassetid://{skillData.icon}`
	else
		image = not (skillData and skillData.icon) and "rbxassetid://0" or skillData.icon
	end

	local v6 = {
		Image = image,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = 0,
		Size = 0,
		BackgroundTransparency = 1
	}
	local udim2

	if v2 then
		udim2 = UDim2.fromScale(0.5, 0.3)
	elseif v then
		udim2 = UDim2.fromScale(0.5, 0.36)
	else
		udim2 = UDim2.fromScale(0.5, 0.37)
	end

	v6.Position = udim2
	local udim3

	if v2 then
		udim3 = UDim2.fromScale(0.68, 0.68)
	elseif v then
		udim3 = UDim2.fromScale(0.92, 0.92)
	else
		udim3 = UDim2.fromScale(1, 1)
	end

	v6.Size = udim3
	children.SkillImage = createElement2("ImageLabel", v6, {
		AspectRatioConstraint = React.createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
	})

	local createElement3 = React.createElement
	local v7 = {
		Text = skillDescription,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = 0,
		TextColor3 = 0,
		TextScaled = true,
		RichText = true,
		FontFace = 0,
		Size = 0,
		BackgroundTransparency = 1,
		TextYAlignment = 0
	}
	local udim4

	if v2 then
		udim4 = UDim2.fromScale(0.5, 0.49)
	elseif v then
		udim4 = UDim2.fromScale(0.5, 0.7)
	else
		udim4 = UDim2.fromScale(0.5, 0.64)
	end

	v7.Position = udim4

	v7.TextColor3 = Color3.fromRGB(255, 255, 255)

	v7.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
	local udim5

	if v2 then
		udim5 = UDim2.fromScale(0.84, 0.13)
	elseif v then
		udim5 = UDim2.fromScale(0.84, 0.22)
	else
		udim5 = UDim2.fromScale(0.8, 0.15)
	end

	v7.Size = udim5
	local textYAlignment

	if v then
		textYAlignment = Enum.TextYAlignment.Center
	else
		textYAlignment = Enum.TextYAlignment.Bottom
	end

	v7.TextYAlignment = textYAlignment
	children.SkillDescription = createElement3("TextLabel", v7, {
		Stroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0),
			Thickness = 2,
			Transparency = 0.25
		})
	})

	children.ResearchStats = v2 and React.createElement(TowerUpgradeStats, {
		Size = UDim2.fromScale(0.84, 0.29),
		Position = UDim2.fromScale(0.5, 0.62),
		AnchorPoint = Vector2.new(0.5, 0),
		CornerRadius = 6,
		ZIndex = 12,
		Visible = visible,
		IsLocked = false,
		IsVertical = true,
		KeepStatsExpanded = true,
		UpgradeStats = upgradeStats
	})

	children.SkillComparison = not v and React.createElement("TextLabel", {
		Text = skillComparison,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = maxedOut and UDim2.fromScale(0.5, 0.86) or UDim2.fromScale(0.5, 0.79),
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		RichText = true,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
		Size = UDim2.fromScale(0.85, 0.06),
		BackgroundTransparency = 1,
		ZIndex = 12
	}, {
		Stroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0),
			Thickness = 2,
			Transparency = 0.25
		})
	})

	children.PurchaseButton = not v and not maxedOut and React.createElement(PurchaseButton, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.93),
		clicked = props.Clicked,
		coinColor = coinColor,
		userSkillPoints = skillPoints,
		skillPriceNumber = skillPriceNumber,
		skillPointCost = skillPointCost
	})

	children.PointerImage = React.createElement("ImageLabel", {
		Image = "http://www.roblox.com/asset/?id=8429335105",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.99, 0.5),
		Size = UDim2.fromScale(0.3, 0.3),
		BackgroundTransparency = 1,
		ZIndex = 10
	}, {
		AspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = 27 / 133
		})
	})

	children.DropShadow = React.createElement("ImageLabel", {
		Image = "http://www.roblox.com/asset/?id=9239716855",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.1, 1.02),
		BackgroundTransparency = 1,
		ImageTransparency = 0.2,
		ZIndex = 9,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(14, 14, 64, 24),
		SliceScale = 1
	}, {
		AspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = 0.646875
		})
	})
	return createElement("Frame", v5, children)
end

return SkillInfo