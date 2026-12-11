local Dependencies = require(script.Parent.Parent.Dependencies)
local react = Dependencies.get("React")
Dependencies.get("Charm")
local reactFlow = Dependencies.get("ReactFlow")

local DialogBubble = require(script.Parent.DialogBubble)
local useDialogRevealText = require(script.Parent.useDialogRevealText)
local useAtom = require(script.Parent.useAtom)

local useSequenceAnimation = reactFlow.useSequenceAnimation
local useGroupAnimation = reactFlow.useGroupAnimation
local useAnimation = reactFlow.useAnimation

local memo = react.memo
local createElement = react.createElement
local useEffect = react.useEffect

local rbxassetfontsfamiliesGothamSSmjson = Font.new(
	"rbxasset://fonts/families/GothamSSm.json",
	Enum.FontWeight.Medium,
	Enum.FontStyle.Normal
)

local rbxassetfontsfamiliesGothamSSmjson2 = Font.new(
	"rbxasset://fonts/families/GothamSSm.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

return memo(function(props)
	local v = useAtom(props.visible)
	local v2 = useAtom(props.interacting)
	local get = props.dialogText.get

	local v3, v4 = useGroupAnimation({
		enable = useSequenceAnimation({
			{
				timestamp = 0.05,
				dialogTransparency = reactFlow.Tween({
					target = 0,
					info = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				})
			}
		}),
		disable = useSequenceAnimation({
			{
				timestamp = 0,
				dialogTransparency = reactFlow.Tween({
					target = 1,
					info = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				})
			}
		})
	}, { dialogTransparency = 1 })

	local v5, v6 = useGroupAnimation({
		enable = useSequenceAnimation({
			{
				timestamp = 0,
				nameTagPosition = reactFlow.Spring({
					target = UDim2.fromScale(0.5, 0),
					damper = 0.5,
					speed = 12
				}),
				nameTagSize = reactFlow.Spring({ target = UDim2.fromScale(0.5, 0.25), speed = 10 }),
				tagIconSize = reactFlow.Spring({ target = UDim2.fromScale(0, 0), speed = 25 }),
				tagIconPosition = reactFlow.Spring({
					target = UDim2.fromScale(0.5, 0.7),
					speed = 20
				})
			},
			{
				timestamp = 0.05,
				backgroundTransparency = reactFlow.Tween({
					target = 0.25,
					info = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				}),
				backgroundSize = reactFlow.Spring({ target = UDim2.fromScale(1, 0.5), speed = 10 })
			}
		}),
		disable = useAnimation({
			nameTagPosition = reactFlow.Spring({
				target = UDim2.fromScale(0.5, 0.6),
				damper = 0.45,
				speed = 10
			}),
			nameTagSize = reactFlow.Spring({ target = UDim2.fromScale(0.5, 0.2), speed = 10 }),
			backgroundTransparency = reactFlow.Tween({
				target = 1,
				info = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			}),
			backgroundSize = reactFlow.Spring({ target = UDim2.fromScale(0.4, 0.5), speed = 10 }),
			tagIconSize = reactFlow.Spring({
				target = UDim2.fromScale(0.06, 0.06),
				damper = 0.2,
				speed = 15
			}),
			tagIconPosition = reactFlow.Spring({ target = UDim2.fromScale(0.5, 0.9), speed = 15 })
		})
	}, {
		nameTagPosition = UDim2.fromScale(0.5, 0),
		backgroundTransparency = 1,
		backgroundSize = UDim2.fromScale(0.4, 0.5),
		tagIconSize = UDim2.fromScale(0.05, 0.05),
		tagIconPosition = UDim2.fromScale(0.5, 0.75),
		nameTagSize = UDim2.fromScale(0.3, 0.3)
	})

	local v7, v8 = useGroupAnimation({
		enable = useAnimation({
			nameTagTransparency = reactFlow.Tween({
				target = 0,
				info = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			})
		}),
		disable = useAnimation({
			nameTagTransparency = reactFlow.Tween({
				target = 1,
				info = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			})
		})
	}, { dialogTransparency = 1, nameTagTransparency = 1 })

	local text, layoutText = useDialogRevealText(get, {
		active = v and v2,
		revealInterval = 0.018,
		speaker = props.dialogBlipSpeaker,
		onShow = function()
			v4("enable")
		end,
		onHide = function()
			v4("disable")
		end
	})

	if layoutText == "" then
		layoutText = text:getValue()
	end

	useEffect(function()
		if v then
			v8("enable")
		else
			v8("disable")
		end

		if v and v2 then
			v6("enable")
		else
			v6("disable")
		end
	end, { v, v2 })

	return createElement(DialogBubble, {
		native = props.native,
		text = text,
		layoutText = layoutText,
		fontFace = rbxassetfontsfamiliesGothamSSmjson,
		textSize = 24,
		minTextSize = 22,
		measureMaxWidth = 10000,
		fitTextMaxWidth = 2476,
		minWidth = 380,
		maxWidth = 2600,
		minHeight = 96,
		horizontalPadding = 124,
		verticalPadding = 42,
		textBlockHeightScale = 0.8,
		textHorizontalInset = 52,
		textVerticalInset = 20,
		textWrapped = false,
		textXAlignment = Enum.TextXAlignment.Center,
		textYAlignment = Enum.TextYAlignment.Center,
		backgroundSize = v5.backgroundSize,
		backgroundTransparency = v5.backgroundTransparency,
		textTransparency = v3.dialogTransparency,
		strokeTransparency = v3.dialogTransparency,
		children = {
			Nametag = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = v5.nameTagPosition,
				Size = v5.nameTagSize,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				BackgroundTransparency = 1,
				FontFace = rbxassetfontsfamiliesGothamSSmjson2,
				Text = props.npcName,
				TextTransparency = v7.nameTagTransparency,
				TextStrokeTransparency = v7.nameTagTransparency
			}),
			TagIcon = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = v5.tagIconPosition,
				Size = v5.tagIconSize,
				BackgroundTransparency = 0,
				Rotation = 45,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderSizePixel = 0
			}, {
				UIAspectRatioConstraint = createElement("UIAspectRatioConstraint"),
				UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.25, 0) }),
				UIStroke = createElement("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					Transparency = 0,
					Thickness = 0.25,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
				})
			})
		}
	})
end)