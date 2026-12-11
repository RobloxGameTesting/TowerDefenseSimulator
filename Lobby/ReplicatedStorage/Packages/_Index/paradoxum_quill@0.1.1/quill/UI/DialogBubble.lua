local TextService = game:GetService("TextService")

local Dependencies = require(script.Parent.Parent.Dependencies)
local createElement = Dependencies.get("React").createElement

local function mergeDictionaries(p, items) -- 2 equivalent calls inferred from this helper
	local clone = table.clone(p)

	if items then
		for k, item in items do
			clone[k] = item
		end
	end

	return clone
end

return function(props)
	local fitTextMaxWidth = props.fitTextMaxWidth or props.measureMaxWidth
	local text = props.layoutText == "" and " " or props.layoutText

	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	getTextBoundsParams.Text = text
	getTextBoundsParams.Font = props.fontFace
	getTextBoundsParams.Size = props.textSize
	getTextBoundsParams.Width = fitTextMaxWidth

	local success, result = pcall(function()
		return TextService:GetTextBoundsAsync(getTextBoundsParams)
	end)

	if not success then
		result = Vector2.new(0, 0)
	end

	local v = math.clamp(math.ceil(result.X + props.horizontalPadding), props.minWidth, props.maxWidth)

	local v2 = math.max(props.minHeight, (math.ceil(result.Y + props.verticalPadding)))

	local v3 = math.max(props.textBlockHeightScale, 0.01)
	local v4 = math.max(props.minHeight, (math.ceil(v2 / v3)))

	return createElement(
		"Frame",
		mergeDictionaries( -- inferred equivalent call
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(v, v4),
				BackgroundTransparency = 1
			},
			props.native
		),
		mergeDictionaries({ -- inferred equivalent call
			TextBlock = createElement(
				"Frame",
				{
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.fromScale(1, props.textBlockHeightScale),
					BackgroundTransparency = 1
				},
				{
					BackgroundFrame = createElement("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = props.backgroundSize,
						BackgroundColor3 = Color3.fromRGB(0, 0, 0),
						BackgroundTransparency = props.backgroundTransparency,
						BorderSizePixel = 0
					}),
					DialogText = createElement("TextLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.new(1, -props.textHorizontalInset, 1, -props.textVerticalInset),
						TextColor3 = props.textColor3 or Color3.fromRGB(255, 255, 255),
						TextScaled = false,
						TextSize = props.textSize,
						TextWrapped = props.textWrapped,
						TextXAlignment = props.textXAlignment,
						TextYAlignment = props.textYAlignment,
						BackgroundTransparency = 1,
						FontFace = props.fontFace,
						Text = props.text,
						TextTransparency = props.textTransparency,
						TextStrokeTransparency = props.strokeTransparency
					})
				}
			)
		}, props.children)
	)
end