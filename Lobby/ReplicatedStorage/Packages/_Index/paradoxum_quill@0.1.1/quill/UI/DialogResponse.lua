local Dependencies = require(script.Parent.Parent.Dependencies)
local react = Dependencies.get("React")
local reactFlow = Dependencies.get("ReactFlow")
Dependencies.get("Charm")

local DialogBubble = require(script.Parent.DialogBubble)
local useDialogRevealText = require(script.Parent.useDialogRevealText)
local useAtom = require(script.Parent.useAtom)

local useSequenceAnimation = reactFlow.useSequenceAnimation
local useGroupAnimation = reactFlow.useGroupAnimation
local memo = react.memo
local createElement = react.createElement
local useEffect = react.useEffect

local rbxassetfontsfamiliesGothamSSmjson = Font.new(
	"rbxasset://fonts/families/GothamSSm.json",
	Enum.FontWeight.Medium,
	Enum.FontStyle.Normal
)

return memo(function(props)
	local active = useAtom(props.visible)
	local get = props.dialogText.get

	local v, v2 = useGroupAnimation({
		show = useSequenceAnimation({
			{
				timestamp = 0,
				backgroundTransparency = reactFlow.Tween({
					target = 0.35,
					info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				}),
				backgroundSize = reactFlow.Spring({ target = UDim2.fromScale(1, 0.6), speed = 12 })
			},
			{
				timestamp = 0.05,
				dialogTransparency = reactFlow.Tween({
					target = 0,
					info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				})
			}
		}),
		hide = useSequenceAnimation({
			{
				timestamp = 0,
				dialogTransparency = reactFlow.Tween({
					target = 1,
					info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				})
			},
			{
				timestamp = 0.05,
				backgroundTransparency = reactFlow.Tween({
					target = 1,
					info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				}),
				backgroundSize = reactFlow.Spring({ target = UDim2.fromScale(0.4, 0.6), speed = 12 })
			}
		})
	}, {
		backgroundTransparency = 1,
		backgroundSize = UDim2.fromScale(0.4, 0.6),
		dialogTransparency = 1
	})

	local text, layoutText = useDialogRevealText(get, {
		active = active,
		revealInterval = 0.018,
		onShow = function()
			v2("show")
		end,
		onHide = function()
			v2("hide")
		end
	})

	if layoutText == "" then
		layoutText = text:getValue()
	end

	useEffect(function()
		if not active then
			v2("hide")
		end
	end, { active })

	return createElement(DialogBubble, {
		native = props.native,
		text = text,
		layoutText = layoutText,
		fontFace = rbxassetfontsfamiliesGothamSSmjson,
		textSize = 20,
		measureMaxWidth = 5000,
		minWidth = 240,
		maxWidth = 1060,
		minHeight = 64,
		horizontalPadding = 48,
		verticalPadding = 30,
		textBlockHeightScale = 0.8,
		textHorizontalInset = 32,
		textVerticalInset = 16,
		textWrapped = false,
		textXAlignment = Enum.TextXAlignment.Center,
		textYAlignment = Enum.TextYAlignment.Center,
		backgroundSize = v.backgroundSize,
		backgroundTransparency = v.backgroundTransparency,
		textTransparency = v.dialogTransparency,
		strokeTransparency = v.dialogTransparency
	})
end)