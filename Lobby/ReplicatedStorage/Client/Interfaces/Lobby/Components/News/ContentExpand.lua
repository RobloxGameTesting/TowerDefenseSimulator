local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local Change = React.Change
local Event = React.Event
local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local color = Color3.fromRGB(247, 250, 252)

local rbxassetfontsfamiliesMontserratjson = Font.new(
	"rbxasset://fonts/families/Montserrat.json",
	Enum.FontWeight.SemiBold,
	Enum.FontStyle.Normal
)

local function stripRichText(value: string) -- 1 equivalent call inferred from this helper
	return string.gsub(value, "<[^>]->", "")
end

local function stripLeadingBullet(value: string) -- 1 equivalent call inferred from this helper
	return string.gsub(value, "^%s*•%s*", "", 1)
end

local function getEntryText(value)
	if typeof(value) == "table" then
		value = value.Text or value.text
	end

	return stripLeadingBullet(tostring(value or ""))
end

local function getEntryProps(text) -- 1 equivalent call inferred from this helper
	if typeof(text) == "table" then
		return text
	end

	return {}
end

local function getContentEntries(props)
	local content = props.Content or props.Lines or props.Items or props.Text or {}

	if typeof(content) == "string" then
		return { content }
	end

	return content
end

local function measureTextHeight(value: string, p: number, size: number, p2: number?)
	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	getTextBoundsParams.Font = rbxassetfontsfamiliesMontserratjson
	getTextBoundsParams.Size = size
	getTextBoundsParams.Text = stripRichText(value) -- inferred equivalent call
	getTextBoundsParams.Width = math.max(1, p)

	local success, result = pcall(function()
		return TextService:GetTextBoundsAsync(getTextBoundsParams)
	end)

	getTextBoundsParams:Destroy()

	if not success then
		return 16
	end

	local v = math.ceil(result.Y)

	if p2 then
		v = math.ceil(v * p2)
	end

	return (math.max(16, v))
end

local function getEntryTextSize(p) -- 3 equivalent calls inferred from this helper
	return if typeof(p.TextSize) == "number" then p.TextSize else 16
end

local function getEntryStyleKey(entryProps)
	return table.concat({
		tostring(entryProps.FontWeight or "SemiBold"),
		tostring(entryProps.RichText ~= false),
		tostring(getEntryTextSize(entryProps)), -- inferred equivalent call
		tostring(entryProps.TextColor3 or color),
		tostring(entryProps.TextXAlignment or Enum.TextXAlignment.Left),
		(tostring(entryProps.TextYAlignment or Enum.TextYAlignment.Top))
	}, "|")
end

local function getBatchText(p) -- 2 equivalent calls inferred from this helper
	return table.concat(p.TextRows, "\n")
end

local function canAppendToTextBatch(data, entryStyleKey: string, list: string): boolean -- 1 equivalent call inferred from this helper
	if not (data and data.StyleKey == entryStyleKey) then
		return false
	end

	return not (#data.TextRows >= 40) and data.TextLength + 1 + #list <= 8000
end

local function getTextBatches(contentEntries)
	local textBatches = {}
	local v = nil

	local function flushTextBatch() -- 3 equivalent calls inferred from this helper
		if not v then
			return
		end

		table.insert(textBatches, v)
		v = nil
	end

	for k, text in contentEntries do
		local entryProps = getEntryProps(text) -- inferred equivalent call

		if typeof(text) == "table" then
			text = text.Text or text.text
		end

		local v2 = stripLeadingBullet(tostring(text or "")) -- inferred equivalent call

		if typeof(entryProps.Height) == "number" then
			flushTextBatch() -- inferred equivalent call
			table.insert(textBatches, {
				Height = entryProps.Height,
				LayoutOrder = k,
				Props = entryProps,
				StyleKey = `height-{k}`,
				TextLength = #v2,
				TextRows = { v2 }
			})
		else
			local entryStyleKey = getEntryStyleKey(entryProps)

			if not canAppendToTextBatch(v, entryStyleKey, v2) then -- inferred equivalent call
				flushTextBatch() -- inferred equivalent call
				v = {
					LayoutOrder = k,
					Props = entryProps,
					StyleKey = entryStyleKey,
					TextLength = 0,
					TextRows = {}
				}
			end

			local v3 = v
			table.insert(v3.TextRows, v2)

			if v3.TextLength == 0 then
				v3.TextLength = #v2
			else
				v3.TextLength += #v2 + 1
			end
		end
	end

	flushTextBatch() -- inferred equivalent call
	return textBatches
end

local function getBatchHeight(data, p: number) -- 1 equivalent call inferred from this helper
	if typeof(data.Height) == "number" then
		return data.Height
	end

	local v = #data.TextRows > 1 and 1.2 or nil
	return measureTextHeight(getBatchText(data), p, getEntryTextSize(data.Props), v) -- inferred equivalent call
end

local function getListHeight(list, state: number)
	local v = math.max(1, state * 0.94)
	local batchHeights = {}
	local total = 34

	for k, item in list do
		local batchHeight = getBatchHeight(item, v) -- inferred equivalent call
		batchHeights[k] = batchHeight
		total += batchHeight

		if k < #list then
			total += 8
		end
	end

	return total, batchHeights
end

return function(props)
	local keepExpanded = props.KeepExpanded or props.DefaultExpanded or props.Expanded == true
	local state, setState = useState(keepExpanded)
	local state2, setState2 = useState(360)

	useEffect(function()
		if props.Expanded ~= nil then
			setState(props.Expanded == true)
		end
	end, { props.Expanded })

	local keepExpanded2 = props.KeepExpanded or state
	local contentEntries = getContentEntries(props)
	local title = props.Title or typeof(props.Text) ~= "string" and "Changes" or props.Text
	local v, v2, v3

	if keepExpanded2 then
		v = getTextBatches(contentEntries)
		v2, v3 = getListHeight(v, state2)
	else
		v2 = 0
		v = {}

		v3 = {}
	end

	local v4 = not keepExpanded2 and 28 or v2 + 10
	local v5 = useTransparencyModifier(props.Transparency)

	local children = {}

	for k, v6 in v do
		local batchText = getBatchText(v6) -- inferred equivalent call
		local props2 = v6.Props

		children[tostring(k)] = createElement(TextLabel, {
			BackgroundTransparency = 1,
			FontWeight = props2.FontWeight or "SemiBold",
			LayoutOrder = v6.LayoutOrder,
			LineHeight = #v6.TextRows > 1 and 1.2 or nil,
			RichText = props2.RichText ~= false,
			Size = UDim2.new(0.94, 0, 0, v3[k]),
			Text = batchText,
			TextColor3 = props2.TextColor3 or color,
			TextScaled = false,
			TextSize = getEntryTextSize(props2), -- inferred equivalent call
			TextWrapped = true,
			TextXAlignment = props2.TextXAlignment or Enum.TextXAlignment.Left,
			TextYAlignment = props2.TextYAlignment or Enum.TextYAlignment.Top,
			Transparency = props.Transparency
		})
	end

	local v6 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(1, 0, 0, v4),
		[Change.AbsoluteSize] = function(p)
			local x = math.floor(p.AbsoluteSize.X)

			if x > 0 and x ~= state2 then
				setState2(x)
			end
		end
	}
	local children2 = {
		expandButton = createElement("TextButton", {
			Active = not props.KeepExpanded,
			AnchorPoint = Vector2.new(0.5, 0),
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			LayoutOrder = props.LayoutOrder,
			Position = UDim2.fromScale(0.5, 0),
			Selectable = not props.KeepExpanded,
			Size = UDim2.new(1, 0, 0, 28),
			Text = "",
			ZIndex = 0,
			[Event.Activated] = function()
				if props.KeepExpanded then
					return
				end

				local v7 = not keepExpanded2
				setState(v7)

				if props.OnExpandedChanged then
					props.OnExpandedChanged(v7)
				end
			end
		}, {
			buttonContainer = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = v5(0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1)
			}, {
				uiGradient = createElement("UIGradient", {
					Color = props.GradientColor or ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 170, 0)),
						ColorSequenceKeypoint.new(0.3, Color3.fromRGB(255, 170, 0)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(186, 124, 0))
					}),
					Rotation = 90
				}),
				uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 5) }),
				expandIcon = not props.KeepExpanded and createElement("ImageLabel", {
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundTransparency = 1,
					Image = keepExpanded2 and "rbxassetid://89267092672390" or "rbxassetid://136808285389414",
					ImageTransparency = v5(0),
					Position = UDim2.fromScale(0.96, 0.52),
					Size = UDim2.fromOffset(15, 8)
				}),
				titleLabel = createElement(TextLabel, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					FontWeight = props.TitleFontWeight or "SemiBold",
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.94, 0.75),
					StrokeThickness = 2,
					Text = title,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					Transparency = props.Transparency
				}, {
					textSizeConstraint = createElement("UITextSizeConstraint", {
						MaxTextSize = props.TitleMaxTextSize or 24
					})
				})
			})
		}),
		expandContainer = 0
	}

	local v7 = {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = props.ContentBackgroundColor3 or Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = v5(props.ContentBackgroundTransparency or 0.5),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.new(1, 0, 0, not keepExpanded2 and 0 or v2),
		ZIndex = -1
	}

	local v8 = {
		uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 5) }),
		uiListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		uiPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, keepExpanded2 and 7 or 0),
			PaddingTop = UDim.new(0, keepExpanded2 and 27 or 0)
		}),
		expandList = 0
	}

	local fragment = React.Fragment

	if not keepExpanded2 then
		children = nil
	end

	v8.expandList = createElement(fragment, {}, children)
	children2.expandContainer = createElement("Frame", v7, v8)
	return createElement("Frame", v6, children2)
end