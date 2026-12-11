local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local MatchmakingCardHoverDetails = require(script.Parent.MatchmakingCardHoverDetails)
local MatchmakingDropShadow = require(script.Parent.MatchmakingDropShadow)
local MatchmakingModel = require(script.Parent.MatchmakingModel)
local MatchmakingModifierArtwork = require(script.Parent.MatchmakingModifierArtwork)
local MatchmakingPvpArtwork = require(script.Parent.MatchmakingPvpArtwork)
local MatchmakingSandboxArtwork = require(script.Parent.MatchmakingSandboxArtwork)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local useCountdown = require(ReplicatedStorage.Client.Interfaces.Hooks.useCountdown)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useRef = React.useRef

local color = Color3.fromRGB(255, 255, 255)
local color2 = Color3.fromRGB(0, 0, 0)
local color3 = Color3.fromRGB(18, 19, 23)
local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(190, 194, 204)),
	ColorSequenceKeypoint.new(0.48, Color3.fromRGB(102, 106, 117)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(38, 41, 48))
})

local restingScale = MatchmakingStyle.motion.restingScale
local cardHoverScale = MatchmakingStyle.motion.cardHoverScale
local cardPressedScale = MatchmakingStyle.motion.cardPressedScale

local vector2 = Vector2.new(5, 3)

local cardRevealStagger = MatchmakingStyle.motion.cardRevealStagger
local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

local function isPressInput(p): boolean
	local userInputType = p.UserInputType

	return userInputType == Enum.UserInputType.MouseButton1
		or userInputType == Enum.UserInputType.Touch
		or string.find(userInputType.Name, "Gamepad", 1, true) ~= nil and p.KeyCode == Enum.KeyCode.ButtonA
		or (p.KeyCode == Enum.KeyCode.Return or p.KeyCode == Enum.KeyCode.Space)
end

local function ReleaseTimer(p)
	local v = useCountdown(p.releasesAt)

	return createElement("Frame", {
		Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(35, 22, 44),
		Position = UDim2.fromScale(0.5, 0),
		Rotation = 2,
		Size = UDim2.fromScale(0.8, 0.1),
		ZIndex = 2
	}, {
		MinimumSize = createElement("UISizeConstraint", { MinSize = Vector2.new(0, 24) }),
		Label = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxassetid://12187373592", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.5, 0.45),
			Size = UDim2.fromScale(1, 1.2),
			Text = v:map(MatchmakingModel.formatReleaseCountdown),
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true
		}, {
			Stroke = createElement("UIStroke", {
				Color = Color3.fromRGB(255, 21, 255),
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Thickness = 0.05,
				Transparency = 0.8
			})
		}),
		Gradient = createElement("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.06875),
				NumberSequenceKeypoint.new(0.5136, 0.275),
				NumberSequenceKeypoint.new(1, 0.8125)
			})
		}),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0.1, 0) }),
		Stroke = createElement("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 })
	})
end

local function MatchmakingCard(props)
	local locked = props.locked == true
	local v = locked and props.lockedImage ~= nil
	local selected = props.selected == true
	local compact = props.compact == true
	local denseChin = props.denseChin == true
	local revealImmediately = props.revealImmediately == true
	local revealed = props.revealed ~= false
	local v2 = math.max(props.revealOrder or 1, 1)
	local parallaxEnabled = props.parallaxEnabled ~= false
	local parallaxSensitivity = props.parallaxSensitivity or 1
	local imageOffset = props.imageOffset or UDim2.fromScale(0, 0)
	local imageScale = math.max(props.imageScale or 1, 0)
	local difficultyArtwork = props.difficultyArtwork
	local background = difficultyArtwork and difficultyArtwork.background
	local character = difficultyArtwork and difficultyArtwork.character

	local parallaxStrength = background and background.parallaxStrength or 1

	local v3 = not character and 0 or (character.parallaxStrength or 1) - parallaxStrength
	local offset

	if background then
		offset = background.offset
	end

	local v4 = not background and 1 or math.max(background.scale or 1, 0)
	local v5 = not character and 1 or math.max(character.scale or 1, 0)
	local artworkDescriptor = props.artworkDescriptor
	local v6

	if props.artwork == nil then
		if artworkDescriptor == nil then
			v6 = false
		else
			v6 = artworkDescriptor.type == "Sandbox" or artworkDescriptor.type == "PVP"
		end
	else
		v6 = true
	end

	local textSize = useFontScale(MatchmakingStyle.getFontSize("header2", compact))
	local textSize2 = useFontScale(MatchmakingStyle.getFontSize("subheader2", compact))
	local v7 = denseChin and (compact and 42 or 58) or compact and 62 or 78
	local v8 = denseChin and (compact and 22 or 50) or compact and 34 or 68
	local v9 = v7 + v8
	local v10 = v8 / v9
	local v11 = v7 - (not compact and 0 or math.min(v8, 20))
	local v12 = useRef(false)
	local v13 = useRef(false)

	local v14, v15 = ReactFlow.useSpring({ damper = 1, speed = 28, start = restingScale })

	local selected2, v16 = ReactFlow.useSpring({
		damper = 1,
		speed = 24,
		start = selected and 1 or 0
	})

	local v17, v18 = ReactFlow.useSpring({ damper = 1, speed = 28, start = 0 })

	local artworkOffset, v19 = ReactFlow.useSpring({ damper = 1, speed = 18, start = Vector2.zero })

	local v20, v21, v22 = ReactFlow.useTween({
		info = tweenInfo,
		start = revealImmediately and 1 or 0,
		target = 1
	})

	local function setScale(target: number) -- 5 equivalent calls inferred from this helper
		v15({ target = target })
	end

	local function resetArtworkOffset() -- 5 equivalent calls inferred from this helper
		v19({ target = Vector2.zero })
	end

	local function updateArtworkOffset(p, p2)
		if not parallaxEnabled or locked then
			return
		end

		local userInputType = p2.UserInputType

		if userInputType ~= Enum.UserInputType.MouseMovement and userInputType ~= Enum.UserInputType.Touch then
			return
		end

		local absoluteSize = p.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		local absolutePosition = p.AbsolutePosition
		local v23 = math.clamp((p2.Position.X - absolutePosition.X) / absoluteSize.X, 0, 1) * 2 - 1

		local v24 = math.clamp((p2.Position.Y - absolutePosition.Y) / absoluteSize.Y, 0, 1) * 2 - 1

		v19({
			target = Vector2.new(v23 * vector2.X, v24 * vector2.Y) * parallaxSensitivity
		})
	end

	local function setHovered(current: boolean) -- 2 equivalent calls inferred from this helper
		v12.current = current

		if not current then
			v13.current = false
			resetArtworkOffset() -- inferred equivalent call
		end

		local v23

		if current and not locked then
			v23 = cardHoverScale
		else
			v23 = restingScale
		end

		setScale(v23) -- inferred equivalent call
		v18({
			target = current and 1 or 0
		})
	end

	useEffect(function()
		if locked or not parallaxEnabled then
			v13.current = false
			resetArtworkOffset() -- inferred equivalent call
		end

		local target

		if locked then
			target = restingScale
		elseif v13.current then
			target = cardPressedScale
		elseif v12.current then
			target = cardHoverScale
		else
			target = restingScale
		end

		v15({ target = target })

		v18({
			target = v12.current and 1 or 0
		})
	end, { locked, parallaxEnabled })

	useEffect(function()
		v16({
			target = selected and 1 or 0
		})
	end, { selected })

	useEffect(function()
		v22()

		if revealImmediately then
			v21({ start = 0, target = 1 }, true)

			return
		end

		v21({ start = 1, target = 0 }, true)

		if not revealed then
			return
		end

		local thread = task.delay(cardRevealStagger * (v2 - 1), function()
			v21({ start = 0, target = 1 })
		end)

		return function()
			task.cancel(thread)
			v22()
		end
	end, { props.revealCycle, revealImmediately, v2, revealed })

	local joinBindings = React.joinBindings({ hover = v17, selected = selected2 })

	local children = {
		DropShadow = createElement(MatchmakingDropShadow, { overscan = 14, zIndex = 0 }),
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.card }),
		BevelGradient = createElement("UIGradient", { Color = colorSequence, Rotation = 90 }),
		Surface = 0,
		InnerGlow = 0,
		BevelOverlay = 0,
		Outline = 0,
		Hitbox = 0
	}

	local v23 = {
		Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = v14:map(function(p)
			local v23 = math.clamp((p - restingScale) / (cardHoverScale - restingScale), 0, 1)

			return Color3.fromRGB(27, 28, 32):Lerp(Color3.fromRGB(37, 39, 45), v23)
		end),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		GroupTransparency = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -4, 1, -4),
		ZIndex = 1
	}

	local v24 = {
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.panel }),
		Artwork = 0,
		HoverDim = 0,
		HoverDetails = 0,
		Chin = 0,
		Locked = 0
	}
	local artwork

	if v6 then
		local v25 = {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Size = UDim2.new(1, 0, 1, -v7),
			ZIndex = 1
		}

		local v26 = {
			Corner = createElement("UICorner", {
				CornerRadius = MatchmakingStyle.cornerRadius.panel
			}),
			Content = 0
		}

		local v27 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = artworkOffset:map(function(p)
				return UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(p.X, p.Y)
			end),
			Size = UDim2.fromScale(1.05, 1.05),
			ZIndex = 1
		}

		local v28 = {
			Scale = createElement("UIScale", { Scale = v14 }),
			Artwork = 0
		}
		local artwork2

		if artworkDescriptor and artworkDescriptor.type == "Sandbox" then
			artwork2 = createElement(MatchmakingSandboxArtwork, {
				artworkOffset = artworkOffset,
				foregroundImage = props.image,
				imageOffset = imageOffset,
				imageScale = imageScale
			})
		elseif artworkDescriptor and artworkDescriptor.type == "PVP" then
			artwork2 = createElement(MatchmakingPvpArtwork, {
				ranked = artworkDescriptor.ranked,
				teamSize = artworkDescriptor.teamSize
			})
		else
			artwork2 = props.artwork
		end

		v28.Artwork = artwork2
		v26.Content = createElement("Frame", v27, v28)
		artwork = createElement("Frame", v25, v26)
	elseif artworkDescriptor and artworkDescriptor.type == "Modifier" then
		artwork = createElement(MatchmakingModifierArtwork, {
			artworkScale = v14,
			artworkOffset = artworkOffset,
			compact = compact,
			gridTexture = artworkDescriptor.gridTexture,
			icon = artworkDescriptor.icon,
			imageOffset = imageOffset,
			imageScale = imageScale,
			mapImage = props.image,
			size = UDim2.new(1, 0, 1, -v7),
			timerEndsAt = props.timerEndsAt
		})
	else
		local v25 = {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Size = UDim2.new(1, 0, 1, -v7),
			ZIndex = 1
		}

		local v26 = {
			Corner = createElement("UICorner", {
				CornerRadius = MatchmakingStyle.cornerRadius.panel
			}),
			Content = 0
		}

		local v27 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = artworkOffset:map(function(p)
				local udim = UDim2.fromScale(0.5, 0.5)
				local v27

				if difficultyArtwork then
					v27 = UDim2.fromScale(0, 0)
				else
					v27 = imageOffset
				end

				return udim + v27 + UDim2.fromOffset(p.X * parallaxStrength, p.Y * parallaxStrength)
			end),
			Size = UDim2.fromScale(
				(difficultyArtwork and 1 or imageScale) * 1.05,
				(difficultyArtwork and 1 or imageScale) * 1.05
			),
			ZIndex = 1
		}

		local v28 = {
			Scale = createElement("UIScale", { Scale = v14 }),
			Image = 0,
			Character = 0
		}

		local v29 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5) + (offset or UDim2.fromScale(0, 0)),
			BackgroundColor3 = background and background.backgroundColor or color,
			BackgroundTransparency = background and background.backgroundTransparency or 1,
			Image = 0,
			ImageColor3 = 0,
			ImageTransparency = 0,
			ScaleType = 0,
			Size = 0,
			ZIndex = 1,
			disableSpinner = true
		}
		local image

		if v then
			image = props.lockedImage
		elseif background then
			image = background.image
		else
			image = props.image
		end

		v29.Image = image

		v29.ImageColor3 = background and background.imageColor or color

		v29.ImageTransparency = background and background.imageTransparency or 0
		local scaleType

		if background then
			scaleType = background.scaleType or Enum.ScaleType.Crop
		else
			scaleType = props.scaleType or Enum.ScaleType.Crop
		end

		v29.ScaleType = scaleType

		v29.Size = UDim2.fromScale(v4, v4)
		v28.Image = createElement(ImageLabel, v29, {
			FadeFrame = difficultyArtwork and createElement("Frame", {
				BackgroundColor3 = difficultyArtwork.fadeColor or color2,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.fromScale(1, 0.75),
				ZIndex = 2
			}, {
				UIGradient = createElement("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1)
					}),
					Rotation = -90
				})
			})
		})
		local character2

		if not (v or not character or character.image == 0) then
			local v30 = {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = character.backgroundColor or color,
				BackgroundTransparency = character.backgroundTransparency or 1,
				Image = character.image,
				ImageColor3 = character.imageColor or color,
				ImageTransparency = character.imageTransparency or 0,
				Position = 0,
				ScaleType = 0,
				Size = 0,
				ZIndex = 2,
				disableSpinner = true
			}
			local position

			if v3 == 0 then
				position = UDim2.fromScale(0.5, 0.5) + (character.offset or UDim2.fromScale(0, 0))
			else
				position = artworkOffset:map(function(p)
					return UDim2.fromScale(0.5, 0.5) + (character.offset or UDim2.fromScale(0, 0)) + UDim2.fromOffset(p.X * v3, p.Y * v3)
				end)
			end

			v30.Position = position

			v30.ScaleType = character.scaleType or Enum.ScaleType.Fit
			v30.Size = UDim2.fromScale(v5, v5)
			character2 = createElement(ImageLabel, v30, {
				ColorGradient = difficultyArtwork and createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
						ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
					}),
					Rotation = -90
				})
			})
		end

		v28.Character = character2
		v26.Content = createElement("Frame", v27, v28)
		artwork = createElement("Frame", v25, v26)
	end

	v24.Artwork = artwork
	local hoverDim

	if props.hoverDetails and not locked then
		hoverDim = createElement("Frame", {
			Active = false,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = v17:map(function(value)
				return 1 - math.clamp(value, 0, 1) * 0.62
			end),
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, -v11),
			ZIndex = 2
		})
	end

	v24.HoverDim = hoverDim
	local hoverDetails

	if props.hoverDetails and not locked then
		hoverDetails = createElement("Frame", {
			Active = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, -v11),
			ZIndex = 8
		}, {
			Content = createElement(MatchmakingCardHoverDetails, {
				compact = compact,
				details = props.hoverDetails,
				hoverAlpha = v17
			})
		})
	end

	v24.HoverDetails = hoverDetails

	local v25 = {
		BackgroundColor3 = color3,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 1, -v9),
		Size = UDim2.new(1, 0, 0, v9),
		ZIndex = 3
	}

	local v26 = {
		Gradient = createElement("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(v10 * 0.7, 0.5),
				NumberSequenceKeypoint.new(v10, 0),
				NumberSequenceKeypoint.new(1, 0)
			})
		}),
		Content = 0
	}

	local v27 = {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(
			denseChin and 10 or compact and 12 or 16,
			v8 + (denseChin and 3 or compact and 5 or 6)
		),
		Size = UDim2.new(
			1,
			denseChin and -20 or compact and -24 or -32,
			0,
			v7 + (denseChin and -6 or compact and -10 or -11)
		),
		ZIndex = 4
	}

	local v28 = {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, denseChin and 0 or 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = 0
	}
	local verticalAlignment

	if denseChin then
		verticalAlignment = Enum.VerticalAlignment.Center
	else
		verticalAlignment = Enum.VerticalAlignment.Top
	end

	v28.VerticalAlignment = verticalAlignment
	v26.Content = createElement("Frame", v27, {
		Layout = createElement("UIListLayout", v28),
		Title = createElement(TextLabel, {
			AnchorPoint = Vector2.zero,
			BackgroundTransparency = 1,
			FontWeight = "Heavy",
			LayoutOrder = 1,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 0, not denseChin and (compact and 23 or 27) or v7 - 6),
			Text = props.title,
			TextColor3 = MatchmakingStyle.colors.text,
			TextScaled = false,
			TextSize = textSize,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4
		}),
		Subtitle = not denseChin and createElement(TextLabel, {
			AnchorPoint = Vector2.zero,
			BackgroundTransparency = 1,
			FontWeight = "Medium",
			LayoutOrder = 2,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 0, compact and 26 or 37),
			Text = props.subtitle,
			TextColor3 = Color3.fromRGB(184, 188, 199),
			TextScaled = false,
			TextSize = textSize2,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 4
		})
	})
	v24.Chin = createElement("Frame", v25, v26)
	local locked2

	if v then
		local v29 = {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, -v7),
			ZIndex = 10
		}

		local v30 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = 137052204118126,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Fit,
			Size = 0,
			ZIndex = 11,
			disableSpinner = true
		}
		local size

		if compact then
			size = UDim2.fromOffset(44, 44)
		else
			size = UDim2.fromOffset(64, 64)
		end

		v30.Size = size
		locked2 = createElement("Frame", v29, { Lock = createElement(ImageLabel, v30) })
	elseif locked then
		locked2 = createElement("Frame", {
			BackgroundColor3 = MatchmakingStyle.colors.overlay,
			BackgroundTransparency = 0.24,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 10
		}, {
			LockPill = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = MatchmakingStyle.colors.surface,
				BackgroundTransparency = MatchmakingStyle.transparency.surface,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, compact and -20 or -32, 0, compact and 54 or 62),
				ZIndex = 11
			}, {
				Corner = createElement("UICorner", {
					CornerRadius = MatchmakingStyle.cornerRadius.panel
				}),
				Stroke = createElement("UIStroke", {
					Color = MatchmakingStyle.colors.borderMuted,
					Transparency = MatchmakingStyle.transparency.border,
					Thickness = MatchmakingStyle.strokeThickness.thin
				}),
				Lock = createElement(ImageLabel, {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					Image = 137052204118126,
					Position = UDim2.fromOffset(13, compact and 27 or 31),
					ScaleType = Enum.ScaleType.Fit,
					Size = UDim2.fromOffset(28, 28),
					ZIndex = 12,
					disableSpinner = true
				}),
				Reason = createElement(TextLabel, {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					FontWeight = "Bold",
					Position = UDim2.fromOffset(50, compact and 27 or 31),
					Size = UDim2.new(1, -62, 0, compact and 36 or 42),
					Text = props.lockReason or "Locked",
					TextColor3 = Color3.fromRGB(240, 242, 247),
					TextScaled = false,
					TextSize = textSize2,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 12
				})
			})
		})
	end

	v24.Locked = locked2
	children.Surface = createElement("CanvasGroup", v23, v24)

	children.InnerGlow = createElement("ImageLabel", {
		Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://88103380194506",
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ImageTransparency = joinBindings:map(function(p)
			return 1 - math.max(math.clamp(p.hover, 0, 1), (math.clamp(p.selected, 0, 1))) * 0.3
		end),
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Stretch,
		Size = UDim2.fromScale(1, 1.01),
		ZIndex = 28
	}, {
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.card })
	})

	children.BevelOverlay = createElement("Frame", {
		Active = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 29
	}, {
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.card }),
		Stroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			BorderStrokePosition = Enum.BorderStrokePosition.Inner,
			Color = MatchmakingStyle.colors.text,
			LineJoinMode = Enum.LineJoinMode.Round,
			Thickness = 2,
			Transparency = 0.12
		}, {
			Gradient = createElement("UIGradient", { Color = colorSequence, Rotation = 90 })
		})
	})

	children.Outline = createElement("Frame", {
		Active = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 30
	}, {
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.card }),
		Stroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			BorderStrokePosition = Enum.BorderStrokePosition.Inner,
			Color = MatchmakingStyle.colors.text,
			LineJoinMode = Enum.LineJoinMode.Round,
			Transparency = joinBindings:map(function(p)
				return 1 - math.max(math.clamp(p.hover, 0, 1), (math.clamp(p.selected, 0, 1)))
			end),
			Thickness = joinBindings:map(function(p)
				return math.max(math.clamp(p.hover, 0, 1), (math.clamp(p.selected, 0, 1))) * 2 + 1
			end)
		})
	})

	local v29 = {
		["Active"] = nil,
		["Active"] = nil,
		["Active"] = nil,
		["Active"] = nil,
		["Active"] = nil,
		["Active"] = nil,
		["Active"] = nil,
		["Active"] = nil,
		Active = true,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Selectable = not locked,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		ZIndex = 40,
		ref = props.buttonRef
	}

	local activated = React.Event.Activated
	local v30

	if not locked then
		v30 = props.onActivated or nil
	end

	v29[activated] = v30
	v29[React.Event.InputBegan] = not locked and (function(_, p)
		if not isPressInput(p) then
			return
		end

		v13.current = true
		setScale(cardPressedScale) -- inferred equivalent call
	end or nil) or nil
	v29[React.Event.InputEnded] = not locked and (function(_, p)
		if not isPressInput(p) then
			return
		end

		v13.current = false
		local v31

		if v12.current then
			v31 = cardHoverScale
		else
			v31 = restingScale
		end

		setScale(v31) -- inferred equivalent call

		if p.UserInputType == Enum.UserInputType.Touch then
			resetArtworkOffset() -- inferred equivalent call
		end
	end or nil) or nil

	v29[React.Event.InputChanged] = parallaxEnabled and not locked and (function(p, p2)
		updateArtworkOffset(p, p2)
	end or nil) or nil
	v29[React.Event.MouseEnter] = function()
		setHovered(true) -- inferred equivalent call
	end
	v29[React.Event.MouseLeave] = function()
		v12.current = false

		v13.current = false
		resetArtworkOffset() -- inferred equivalent call
		setScale(restingScale) -- inferred equivalent call
		v18({ target = 0 })
	end
	v29[React.Event.SelectionGained] = not locked and (function()
		setHovered(true) -- inferred equivalent call
	end or nil) or nil
	v29[React.Event.SelectionLost] = not locked and (function()
		v12.current = false

		v13.current = false
		resetArtworkOffset() -- inferred equivalent call
		setScale(restingScale) -- inferred equivalent call
		v18({ target = 0 })
	end or nil) or nil
	children.Hitbox = createElement("TextButton", v29)

	local v31 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		LayoutOrder = props.layoutOrder,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = props.size or UDim2.fromOffset(256, 206)
	}
	local v32 = {
		RevealClip = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 14, 1, 14)
		}, {
			Card = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = MatchmakingStyle.colors.text,
				BorderSizePixel = 0,
				ClipsDescendants = false,
				Position = v20:map(function(p)
					return UDim2.fromScale(0.5, 0.5 + 1 * (1 - p))
				end),
				Size = UDim2.new(1, -14, 1, -14)
			}, children)
		}),
		ReleaseTimer = 0
	}
	local releaseTimer

	if locked and revealed and props.releasesAt then
		releaseTimer = createElement(ReleaseTimer, { releasesAt = props.releasesAt })
	end

	v32.ReleaseTimer = releaseTimer
	return createElement("Frame", v31, v32)
end

return memo(MatchmakingCard)