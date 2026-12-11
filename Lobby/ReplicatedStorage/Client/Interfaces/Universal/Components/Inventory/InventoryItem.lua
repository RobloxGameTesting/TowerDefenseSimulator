local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CharmPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.CharmPreview)

local ConsumablePreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.ConsumablePreview)
local CratePreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.CratePreview)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local CustomSkinRarityComponent = require(ReplicatedStorage.Client.Interfaces.Universal.Components.CustomSkinRarityComponent)
local EmotePreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.EmotePreview)
local FlairPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.FlairPreview)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local RarityColors = require(ReplicatedStorage.Shared.Modules.RarityColors)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Sift = require(ReplicatedStorage.Packages.Sift)
local Spotlight = require(ReplicatedStorage.Client.Interfaces.Components.Spotlight)
local SpotlightStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SpotlightStore)

local StickerPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.StickerPreview)
local TagPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.TagPreview)
local TextMarquee = require(ReplicatedStorage.Client.Interfaces.Universal.Components.TextMarquee)
local TowerPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.TowerPreview)
local useAspectRatio = require(ReplicatedStorage.Client.Interfaces.Hooks.useAspectRatio)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useTowers = require(ReplicatedStorage.Client.Interfaces.Hooks.useTowers)

local createElement = React.createElement

local function TowerItem(props)
	local v = useTowers()[props.towerName or "Scout"]
	local v2 = v and v.Properties.SkinData[props.skin or "Default"]

	if not v2 then
		warn("NO SKIN DATA FOR", props.towerName)
		return
	end

	local kind = props.type or "tower"

	local v3 = useFontScale({ scale = 1 })
	local v4 = useSound("Click")

	local v5 = RarityColors[props.forcedRarity or v2.Rarity] or RarityColors[1]

	local children = props.children or {}

	if props.type == "crate" then
		v3 *= 1.25
	end

	children.Effect = createElement(CustomSkinRarityComponent, {
		Rarity = props.forcedRarity or v2.Rarity
	})

	local thickness, v6 = ReactFlow.useTween({
		start = 0.02,
		target = 0.02,
		info = TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	})

	local color = props.owned and Color3.new(1, 1, 1) or Color3.fromRGB(83, 83, 83)

	local v7, v8 = ReactFlow.useSpring({ start = 0.1, target = 0.1, damper = 0.6, speed = 20 })

	local v9 = useAspectRatio()

	React.useEffect(function()
		if not props.selected then
			return
		end

		v8({ start = 0.1, target = 0.01 })
	end, { props.selected })

	local mapped = v7:map(function(p)
		return UDim.new(p, 0)
	end)

	local v10, v11 = ReactFlow.useSpring({ target = 1, start = 1, damper = 0.6, speed = 40 })

	local state, setState = React.useState(false)

	local imageTransparency, v12 = ReactFlow.useTween({
		start = 1,
		target = 1,
		info = TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	})

	local ref = React.useRef(nil)

	React.useEffect(function()
		local thread = task.spawn(function()
			if props.selected then
				while true do
					v6({ target = 0.015 })
					v12({ target = 0.1 })
					task.wait(0.4)
					v6({ target = 0.04 })
					v12({ target = 0.6 })
					task.wait(0.4)
				end
			else
				v6({ target = 0.08 })
				v12({ target = 1 })
			end
		end)
		return function()
			task.cancel(thread)
		end
	end, { props.selected })

	local previewName = props.previewName or props.forcedText
	local formatted = `{props.spotlightPrefix or kind}:{props.towerName or previewName}`

	local joined = Sift.Dictionary.join({
		BackgroundTransparency = 1,
		Selectable = true,
		Size = UDim2.fromOffset(200, 185),
		LayoutOrder = props.layOutOrder,
		ref = ref
	}, props.native or {})

	local v13 = {
		uIScale = createElement("UIScale", {
			Scale = props.scale or props.cantAnimate and 1 or v10
		}),
		spotlight = 0,
		main = 0
	}
	local spotlight

	if not props.disableSpotlight then
		spotlight = createElement(Spotlight, { name = formatted })
	end

	v13.spotlight = spotlight

	local v14 = {
		Active = true,
		BackgroundTransparency = 1,
		Selectable = true,
		Size = UDim2.fromScale(1, 1),
		[React.Event.Activated] = function()
			v4()
			props.onClick(props.towerName)

			if props.disableSpotlight then
				return
			end

			SpotlightStore.fire(formatted)
		end,
		[React.Event.MouseButton1Down] = function()
			v11({ target = 0.95 })
		end,
		[React.Event.MouseButton1Up] = function()
			v11({ target = 1.1 })
		end,
		[React.Event.MouseEnter] = function()
			if props.onEnter then
				props.onEnter()
			end

			setState(true)
			v11({ target = 1.1 })
		end,
		[React.Event.MouseLeave] = function()
			if props.onLeave then
				props.onLeave()
			end

			setState(false)
			v11({ target = 1 })
		end
	}
	local children2 = {
		darkeningFrame = props.darkened and createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.3,
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ZIndex = 100000
		}),
		stickerPreview = kind == "stickers" and createElement(StickerPreview, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color,
			ZIndex = 3,
			ClipsDescendants = true,
			icon = false,
			name = previewName,
			playing = state
		}),
		flairPreview = kind == "flairs" and createElement(FlairPreview, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color,
			ZIndex = 3,
			ClipsDescendants = true,
			icon = false,
			name = previewName,
			playing = state
		}),
		totemPreview = kind == "totems" and createElement(CharmPreview, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.1, 1.1),
			ImageColor3 = color,
			ZIndex = 3,
			ClipsDescendants = true,
			icon = false,
			name = previewName,
			playing = state
		}),
		tagPreview = kind == "tags" and createElement(TagPreview, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.1, 1.1),
			ImageColor3 = color,
			ZIndex = 3,
			ClipsDescendants = true,
			icon = false,
			name = previewName,
			playing = state
		}),
		emoteViewport = kind == "emotes" and createElement(EmotePreview, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.2, 1.2),
			ImageColor3 = color,
			ZIndex = 3,
			ClipsDescendants = true,
			icon = false,
			name = previewName,
			playing = state
		}),
		consumableIcon = kind == "consumable" and createElement(ConsumablePreview, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.2, 1.2),
			ImageColor3 = color,
			ZIndex = 3,
			ClipsDescendants = true,
			icon = false,
			name = previewName
		}),
		forcedIconLabel = props.forcedIcon and createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = props.forcedIcon,
			ImageColor3 = color,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.8),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 3
		}),
		crateIcon = kind == "crate" and createElement(CratePreview, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color,
			ZIndex = 3,
			ClipsDescendants = true,
			icon = false,
			name = previewName
		}),
		towerViewport = 0,
		topThing = 0,
		background = 0,
		children = 0,
		towerViewportShadow = 0,
		glowSelected = 0,
		selectedFrame = 0,
		bG = 0,
		accent = 0,
		weightAmount = 0,
		amountLeft = 0,
		uIAspectRatioConstraint = 0,
		displayName = 0
	}

	local towerViewport = props.towerName

	if towerViewport then
		local v15 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.2, 1.2),
			ImageColor3 = 0,
			pause = true,
			animate = true,
			tower = 0,
			skin = 0,
			shadow = false,
			icon = true,
			ZIndex = 3,
			ClipsDescendants = true
		}
		color = props.darkened and Color3.fromRGB(150, 150, 150) or color
		v15.ImageColor3 = color

		v15.tower = props.towerName
		v15.skin = props.skin or "Default"
		towerViewport = createElement(TowerPreview, v15, {
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
		})
	end

	children2.towerViewport = towerViewport

	children2.topThing = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0.18, 0.18),
		BorderSizePixel = 0,
		ZIndex = 999999,
		Visible = props.equiped or not props.owned
	}, {
		icon = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = props.equiped and "rbxassetid://8418292821" or "rbxassetid://8418293221",
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(1, 1)
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) }),
		aspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
	})

	children2.background = createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		BackgroundTransparency = 0.8,
		Visible = not props.owned,
		ZIndex = 999
	})

	children2.children = createElement(React.Fragment, nil, children)

	children2.towerViewportShadow = props.towerName and createElement(TowerPreview, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.52, 0.52),
		Size = UDim2.fromScale(1.2, 1.2),
		pause = true,
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 0.3,
		animate = true,
		tower = props.towerName,
		skin = props.skin or "Default",
		shadow = false,
		icon = true,
		ZIndex = 3,
		ClipsDescendants = true
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
	})

	children2.glowSelected = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://102413898432149",
		ImageColor3 = Color3.fromRGB(255, 157, 0),
		ImageTransparency = imageTransparency,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.4, 1.4),
		SliceCenter = Rect.new(256, 256, 512, 512),
		ZIndex = -12
	})

	children2.selectedFrame = createElement(
		"Frame",
		{ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 99999 },
		{
			stroke = createElement("UIStroke", {
				Color = Color3.fromRGB(255, 225, 0),
				Thickness = thickness,
				Enabled = props.selected,
				BorderOffset = mapped,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			}),
			iCorner = createElement("UICorner", { CornerRadius = UDim.new(0.0123457, 0) })
		}
	)

	children2.bG = createElement("Frame", {
		BackgroundColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromScale(1, 1)
	}, {
		accent = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.844757, 0.884116)
			},
			{
				uIStroke = createElement("UIStroke", {
					Color = v5:Lerp(Color3.new(0, 0, 0), 0.3),
					Thickness = 0.02,
					Transparency = 0.5,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
				})
			}
		),
		uIGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, v5:Lerp(Color3.new(0, 0, 0), 0.3)),
				ColorSequenceKeypoint.new(1, Color3.new())
			}),
			Rotation = -90
		}),
		uIStroke = createElement("UIStroke", {
			Color = v5:Lerp(Color3.new(1, 1, 1), 0.1),
			Thickness = 0.02,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.0123457, 0) })
	})

	children2.accent = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://130886444201134",
		ImageColor3 = props.greenColor and Color3.new(0, 1, 0.3) or Color3.fromRGB(255, 255, 255),
		Position = UDim2.fromScale(0.114543, 0.0832109),
		Size = UDim2.fromScale(0.178881, 0.129949),
		ScaleType = Enum.ScaleType.Fit
	})

	children2.weightAmount = props.weightAmount and createElement("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.9),
		Size = UDim2.fromScale(0, 1),
		Text = props.weightAmount and `{string.format("%.2f%%", props.weightAmount)}` or "",
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = math.round(2 * v3),
		Font = Enum.Font.GothamBold,
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 999999
	}, {
		uIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(31, 31, 31),
			Thickness = 0.16,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		})
	})

	children2.amountLeft = props.owned and createElement("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.9, 0.9),
		Size = UDim2.fromScale(0, 1),
		Text = props.ownedAmount and `x{tostring(props.ownedAmount)}` or "",
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = math.round(1.6 * v3),
		Font = Enum.Font.GothamBold,
		AutomaticSize = Enum.AutomaticSize.X,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 9999
	}, {
		uIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(31, 31, 31),
			Thickness = 0.16,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		})
	})

	children2.uIAspectRatioConstraint = not props.noAspect
		and createElement("UIAspectRatioConstraint", { AspectRatio = 0.78 })

	local displayName = not props.weightAmount

	if displayName then
		local v15 = {
			AnchorPoint = Vector2.new(0.5, props.ownedAmount and 0 or 1),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum2.FontWeight.Bold,
				Enum2.FontStyle.Normal
			),
			Position = 0,
			Size = 0,
			Text = 0,
			TextColor3 = 0,
			TextWrapped = true,
			TextYAlignment = 0,
			TextSize = 0,
			ZIndex = 5,
			Visible = 0,
			padding = 0,
			hoverRef = 0
		}
		local position

		if props.ownedAmount then
			position = UDim2.fromScale(0.5, 0.04)
		else
			position = UDim2.fromScale(0.5, 0.96)
		end

		v15.Position = position

		v15.Size = UDim2.fromScale(0.9, 0.5)
		v15.Text = props.forcedText or v2 and v2.DisplayName or v and v.Properties.DisplayName or props.towerName

		v15.TextColor3 = Color3.new(1, 1, 1)

		v15.TextYAlignment = props.ownedAmount and Enum.TextYAlignment.Top or Enum.TextYAlignment.Bottom
		v15.TextSize = math.round(1.05 * v3) / v9

		v15.Visible = props.type ~= "tags" and props.type ~= "flairs"

		v15.padding = UDim.new(0, 5)
		v15.hoverRef = ref
		displayName = createElement(TextMarquee, v15, {
			uIStroke = createElement("UIStroke", {
				Thickness = 0.16,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			})
		})
	end

	children2.displayName = displayName
	v13.main = createElement("ImageButton", v14, children2)
	return createElement("Frame", joined, v13)
end

return React.memo(TowerItem)