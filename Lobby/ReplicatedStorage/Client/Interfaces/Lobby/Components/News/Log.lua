local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local UsernameFromId = require(ReplicatedStorage.Shared.Modules.UsernameFromId)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect

local v = {
	["[h1]"] = {
		TextColor3 = Color3.fromRGB(255, 255, 255),
		FontFace = Font.fromEnum(Enum.Font.SourceSansBold)
	},
	Default = {}
}

local function extractUserIds(value: string?, p) -- 4 equivalent calls inferred from this helper
	if not value then
		return
	end

	for k in string.gmatch(value, "{%$userId:(%d+)}") do
		local v2 = tonumber(k)

		if v2 then
			p[v2] = true
		end
	end
end

local function replaceUserIds(value: string, state)
	return string.gsub(value, "{%$userId:(%d+)}", function(p)
		local v2 = tonumber(p)
		return `<font color="rgb(100,200,255)">@{state[v2] or `User#{v2}`}</font>`
	end)
end

local function injectProps(p, items) -- 2 equivalent calls inferred from this helper
	for k, item in pairs(items) do
		if k ~= "Manipulate" then
			p[k] = item
		end
	end

	return p
end

local function copyProps(props) -- 2 equivalent calls inferred from this helper
	local result = {}

	for k, item in pairs(props) do
		result[k] = item
	end

	return result
end

local function FunctionPoint(data)
	return data.Render(data.LayoutOrder, data.LogProps)
end

return function(props)
	local v2 = {}
	extractUserIds(props.SubjectName, v2) -- inferred equivalent call
	extractUserIds(props.HeaderName, v2) -- inferred equivalent call
	extractUserIds(props.HeaderSubject, v2) -- inferred equivalent call

	for _, point in props.Points do
		if typeof(point) == "string" then
			extractUserIds(point, v2) -- inferred equivalent call
		end
	end

	local v3 = {}

	for k in v2 do
		table.insert(v3, k)
	end

	table.sort(v3)
	local joined = table.concat(v3, ",")

	local state, setState = useState({})

	useEffect(function()
		if #v3 == 0 then
			setState({})
			return
		end

		local flag = false
		local thread = task.spawn(function()
			local v4 = {}

			for _, v5 in v3 do
				if flag then
					return
				end

				local usernameFromId = UsernameFromId(v5)

				if not usernameFromId or usernameFromId == "" then
					usernameFromId = `User#{v5}`
				end

				v4[v5] = usernameFromId
			end

			if not flag then
				setState(v4)
			end
		end)

		return function()
			flag = true

			if thread then
				task.cancel(thread)
			end
		end
	end, { joined })

	local function resolveText(p: string) -- 3 equivalent calls inferred from this helper
		if #v3 == 0 then
			return p
		end

		return replaceUserIds(p, state)
	end

	local header

	if type(props.HeaderName) == "string" then
		header = props.HeaderName ~= ""
	else
		header = false
	end

	local headerSubject

	if type(props.HeaderSubject) == "string" then
		headerSubject = props.HeaderSubject ~= ""
	else
		headerSubject = false
	end

	local v4 = header or headerSubject

	local children = {}
	local color

	if v4 then
		color = Color3.new(1, 1, 1)
	else
		color = Color3.fromRGB(255, 255, 127)
	end

	local v5 = v4 and "\n\n" or "\n"
	local v6 = nil
	local count = 0

	local function createPointTextLabel(p, flag: boolean)
		local uiPadding

		if flag then
			uiPadding = createElement("UIPadding", { PaddingLeft = UDim.new(0, 15) })
		end

		return createElement(TextLabel, p, { uiPadding = uiPadding })
	end

	local function createBulletedPoints(props2)
		local children2 = {}

		for k, textRow in props2.TextRows do
			local result = copyProps(props2.Props) -- inferred equivalent call
			result.Text = textRow
			result.Size = UDim2.fromScale(1, 0)
			result.LayoutOrder = k
			result.LineHeight = 1.2

			children2[`point-{k}`] = createElement(TextLabel, result, {
				uiPadding = createElement("UIPadding", { PaddingLeft = UDim.new(0, 24) }),
				bullet = createElement(TextLabel, {
					AnchorPoint = Vector2.zero,
					Position = UDim2.fromOffset(-9, 0),
					Size = UDim2.fromOffset(9, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					Text = "•",
					TextColor3 = result.TextColor3,
					TextSize = result.TextSize,
					TextScaled = false,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					LineHeight = 1.2,
					FontWeight = result.FontWeight,
					TextTransparency = result.TextTransparency
				})
			})
		end

		return createElement(
			"Frame",
			{
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = props2.LayoutOrder,
				Size = props2.Props.Size
			},
			{
				uiList = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					Padding = UDim.new(0, 3),
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				rows = createElement(React.Fragment, nil, children2)
			}
		)
	end

	local function flushTextBatch()
		if not v6 then
			return
		end

		count += 1

		local v7 = v6
		local formatted = `text-{v7.LayoutOrder}-{count}`
		v6 = nil

		if v7.StyleKey == "bulleted-body" then
			children[formatted] = createBulletedPoints(v7)
			return
		end

		local result = copyProps(v7.Props) -- inferred equivalent call
		result.Text = table.concat(v7.TextRows, v5)

		if #v7.TextRows > 1 then
			result.LineHeight = 1.2
		end

		children[formatted] = createPointTextLabel(result, not v4)
	end

	local function canAppendToTextBatch(styleKey: string, list: string): boolean -- 1 equivalent call inferred from this helper
		if not v6 then
			return false
		end

		return v6.StyleKey == styleKey and not (#v6.TextRows >= 40) and v6.TextLength + #v5 + #list <= 8000
	end

	local function appendTextPoint(i: number, pointTextData, styleKey: string, list: string)
		if not canAppendToTextBatch(styleKey, list) then -- inferred equivalent call
			flushTextBatch()
			local props2 = {}

			local v7 = {
				LayoutOrder = i,
				Props = 0,
				StyleKey = 0,
				TextRows = 0,
				TextLength = 0
			}

			for k, item in pairs(pointTextData) do
				props2[k] = item
			end

			v7.Props = props2
			v7.StyleKey = styleKey
			v7.TextRows = {}
			v6 = v7
		end

		local v7 = v6
		table.insert(v7.TextRows, list)

		if v7.TextLength == 0 then
			v7.TextLength = #list
		else
			v7.TextLength += #v5 + #list
		end
	end

	local function getPointTextData(i: number, point: string)
		local v7 = {
			RichText = true,
			Size = UDim2.fromScale(0.919, 0),
			TextColor3 = color,
			TextSize = 16,
			TextScaled = false,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			LayoutOrder = i,
			AutomaticSize = Enum.AutomaticSize.Y,
			FontWeight = "SemiBold",
			TextTransparency = props.Transparency
		}
		local v8 = v4 and "header-points" or "body-points"
		local v9 = false

		for k, v10 in pairs(v) do
			if k ~= "Default" and string.sub(point, 1, #k) == k then
				injectProps(v7, v10) -- inferred equivalent call
				point = string.sub(point, #k + 1)

				v8 = `header-{k}`
				v9 = v10
				break
			end
		end

		if not (v9 or v4) then
			injectProps(v7, v.Default) -- inferred equivalent call
			v9 = v.Default
			v8 = "bulleted-body"
		end

		local v10 = string.gsub(point, "^%s*(.-)%s*$", "%1")

		if v9 and v9.Manipulate then
			v10 = v9.Manipulate(v10)
		end

		return v7, v8, resolveText(v10)
	end

	for i, point in ipairs(props.Points) do
		if typeof(point) == "string" then
			local pointTextData, styleKey, v7 = getPointTextData(i, point)
			appendTextPoint(i, pointTextData, styleKey, v7)
		elseif typeof(point) == "function" then
			flushTextBatch()
			children[`function-{i}-{tostring(point)}`] = createElement(FunctionPoint, {
				LayoutOrder = i,
				LogProps = props,
				Render = point
			})
		else
			error("Invalid point type: " .. typeof(point))
		end
	end

	flushTextBatch()

	local v7 = {
		Size = props.Size or UDim2.fromScale(1, 0),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder
	}
	local v8 = {
		uiList = createElement("UIListLayout", {
			Padding = UDim.new(0, 13),
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		uiPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 8),
			PaddingTop = UDim.new(0, 8)
		}),
		subject = 0,
		headerFrame = 0,
		points = 0
	}

	local subject = props.SubjectName

	if subject then
		subject = createElement(TextLabel, {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(0.919, 0),
			RichText = true,
			Text = resolveText(props.SubjectName), -- inferred equivalent call
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 20,
			TextScaled = false,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextTransparency = props.Transparency,
			LayoutOrder = -1,
			FontWeight = "Black"
		})
	end

	v8.subject = subject
	local headerFrame

	if v4 then
		local v9 = {
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y
		}
		local v10 = {
			uiList = createElement("UIListLayout", {
				Padding = UDim.new(0, 8),
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top
			}),
			header = 0,
			headerSubject = 0
		}

		if header then
			header = createElement(TextLabel, {
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.fromScale(1, 0),
				RichText = true,
				Text = resolveText(props.HeaderName), -- inferred equivalent call
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 28,
				TextScaled = false,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextTransparency = props.Transparency,
				LayoutOrder = -1,
				FontWeight = "ExtraBold"
			}, {
				textSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 49 })
			})
		end

		v10.header = header

		if headerSubject then
			headerSubject = createElement(TextLabel, {
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.fromScale(1, 0),
				RichText = true,
				Text = resolveText(props.HeaderSubject), -- inferred equivalent call
				TextColor3 = Color3.fromRGB(207, 207, 207),
				TextSize = 16,
				TextScaled = false,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextTransparency = props.Transparency,
				LayoutOrder = 0,
				FontWeight = "Bold",
				AnchorPoint = Vector2.zero
			}, {
				textSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 23 })
			})
		end

		v10.headerSubject = headerSubject
		headerFrame = createElement("Frame", v9, v10)
	else
		headerFrame = v4
	end

	v8.headerFrame = headerFrame

	v8.points = React.createElement(React.Fragment, {}, children)
	return createElement("Frame", v7, v8)
end