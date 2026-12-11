local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local import = require(ReplicatedStorage2:WaitForChild("rbxts"):WaitForChild("RuntimeLib")).import
local script = script
local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
local textService = import(script, ReplicatedStorage3, "rbxts", "node_modules", "@rbxts", "services").TextService

local function mapBinding(text, fn) -- 1 equivalent call inferred from this helper
	if type(text) == "table" then
		return text:map(function(p)
			return fn(p)
		end)
	end

	return fn(text)
end

local function hasContent(content): boolean -- 1 equivalent call inferred from this helper
	if content == nil then
		return false
	end

	for _, _ in content do
		return true
	end

	return false
end

local function getTextBounds(text, size)
	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	getTextBoundsParams.Width = 192
	getTextBoundsParams.Size = size
	getTextBoundsParams.Text = text
	getTextBoundsParams.Font = Font.new(
		"rbxasset://fonts/families/GothamSSm.json",
		Enum.FontWeight.Bold,
		Enum.FontStyle.Normal
	)

	local textBoundsAsync = textService:GetTextBoundsAsync(getTextBoundsParams)
	return UDim2.fromOffset(math.min(192, textBoundsAsync.X), 0)
end

local function TooltipHeader(p)
	local createElement = React.createElement
	local v = {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		Text = p.Text,
		TextColor3 = Color3.fromRGB(232, 232, 232),
		TextSize = 16,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Size = 0,
		TextXAlignment = 0,
		key = "header"
	}

	local maxSize = p.MaxSize
	local function fn(p2) -- 1 equivalent call inferred from this helper
		local udim2 = UDim2

		local v2 = p2 == nil and 0 or p2

		return udim2.fromOffset(v2, 18)
	end

	local size

	if type(maxSize) == "table" then
		size = maxSize:map(function(p2)
			return fn(p2)
		end)
	else
		size = fn(maxSize) -- inferred equivalent call
	end

	v.Size = size

	v.TextXAlignment = Enum.TextXAlignment.Center
	return createElement("TextLabel", v, {
		React.createElement("UIStroke", { key = "UIStroke", Thickness = 2, Transparency = 0.01 })
	})
end

local function TooltipSubject(props)
	local createElement = React.createElement
	local v = {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		Text = props.Text,
		TextColor3 = Color3.fromRGB(255, 170, 0),
		TextSize = 12,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextXAlignment = Enum.TextXAlignment.Center,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Position = 0,
		key = "subject"
	}
	local maxSize = props.MaxSize
	local function fn(p) -- 1 equivalent call inferred from this helper
		local udim2 = UDim2

		local v2 = p == nil and 0 or p

		return udim2.fromOffset(v2, 18)
	end

	local size

	if type(maxSize) == "table" then
		size = maxSize:map(function(p)
			return fn(p)
		end)
	else
		size = fn(maxSize) -- inferred equivalent call
	end

	v.Size = size

	v.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	v.Position = UDim2.fromOffset(0, 20)
	return createElement("TextLabel", v, {
		React.createElement("UIPadding", {
			key = "UIPadding",
			PaddingBottom = UDim.new(0, 4),
			PaddingTop = UDim.new(0, 4)
		}),
		React.createElement("UIStroke", { key = "UIStroke", Thickness = 2, Transparency = 0.01 }),
		React.createElement("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderSizePixel = 0,
			LayoutOrder = 3,
			Position = UDim2.fromOffset(0, 22),
			Size = UDim2.new(1, 0, 0, 1),
			key = "Divider",
			Visible = props.Divider ~= false
		}, { React.createElement("UIGradient", {
				key = "UIGradient",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.25),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(0.8, 0.25),
					NumberSequenceKeypoint.new(1, 1)
				})
			}) })
	})
end

local function TooltipLine(props)
	local maxSize = props.MaxSize
	local function fn(p)
		return p == nil and 0 or p
	end

	local v

	if type(maxSize) == "table" then
		v = maxSize:map(function(p)
			return fn(p)
		end)
	else
		v = maxSize == nil and 0 or maxSize
	end

	if props.Icon == nil then
		local createElement = React.createElement
		local v2 = {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			LineHeight = 1.2,
			Text = 0,
			LayoutOrder = 0,
			TextColor3 = 0,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = 0,
			AutomaticSize = 0,
			BackgroundColor3 = 0,
			BackgroundTransparency = 1,
			Size = 0,
			RichText = true,
			key = "value"
		}

		local function fn2(p)
			return (props.Bullets == false and "" or "•") .. " " .. (p == nil and "" or p)
		end

		v2.Text = mapBinding(props.Text, fn2) -- inferred equivalent call

		v2.LayoutOrder = props.LayoutOrder
		v2.TextColor3 = Color3.fromRGB(255, 255, 255)

		v2.TextXAlignment = Enum.TextXAlignment.Left
		v2.AutomaticSize = Enum.AutomaticSize.Y
		v2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

		local function fn3(p) -- 1 equivalent call inferred from this helper
			return UDim2.fromOffset(p, 0)
		end

		local size

		if type(v) == "table" then
			size = v:map(function(p)
				return fn3(p)
			end)
		else
			size = fn3(v) -- inferred equivalent call
		end

		v2.Size = size
		return createElement("TextLabel", v2, { React.createElement("UIPadding", {
				key = "UIPadding",
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 8)
			}) })
	else
		local createElement = React.createElement
		local v2 = {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = props.LayoutOrder,
			Size = 0,
			key = "valueIcon"
		}
		local function fn2(p) -- 1 equivalent call inferred from this helper
			return UDim2.fromOffset(p, 0)
		end

		local size

		if type(v) == "table" then
			size = v:map(function(p)
				return fn2(p)
			end)
		else
			size = fn2(v) -- inferred equivalent call
		end

		v2.Size = size

		local createElement2 = React.createElement
		local icon = props.Icon
		local function fn3(value) -- 1 equivalent call inferred from this helper
			if value == nil then
				return ""
			end

			if string.match(value, "^rbxassetid://") then
				return value
			end

			return "rbxassetid://" .. value
		end

		if type(icon) == "table" then
			icon = icon:map(function(p)
				return fn3(p)
			end)
		else
			icon = fn3(icon) -- inferred equivalent call
		end

		return createElement("Frame", v2, {
			createElement2("ImageLabel", {
				Image = icon,
				AnchorPoint = Vector2.new(0, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromOffset(20, 20),
				key = "icon"
			}),
			React.createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				LineHeight = 0.9,
				Text = props.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = Color3.fromRGB(255, 255, 127),
				TextSize = 12,
				TextWrapped = true,
				RichText = true,
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(22, 0),
				Size = UDim2.new(1, -20, 0, 0),
				key = "value"
			}, { React.createElement("UIPadding", {
					key = "UIPadding",
					PaddingRight = UDim.new(0, 8),
					PaddingTop = UDim.new(0, 4),
					PaddingBottom = UDim.new(0, 8)
				}) })
		})
	end
end

return {
	TooltipHeader = TooltipHeader,
	TooltipSubject = TooltipSubject,
	TooltipLine = TooltipLine,
	TooltipWindow = function(props)
		local children = {}
		local maxValue = 0
		local v

		if props.Subject == nil then
			v = hasContent(props.Content) -- inferred equivalent call
		else
			v = true
		end

		local v2 = v and 8 or 4

		if props.Header ~= nil then
			maxValue = math.max(maxValue, getTextBounds(props.Header, 16).X.Offset)
		end

		if props.Subject ~= nil then
			maxValue = math.max(maxValue, getTextBounds(props.Subject, 16).X.Offset)
		end

		local content = props.Content

		if content ~= nil then
			for _, v3 in content do
				local offset = getTextBounds(v3.Text, 12).X.Offset
				maxValue = math.max(maxValue, offset)
			end
		end

		local content2 = props.Content

		if content2 ~= nil then
			for k, v3 in content2 do
				local v4 = k - 1
				table.insert(children, (React.createElement(TooltipLine, {
					Bullets = props.Bullets,
					MaxSize = maxValue,
					Text = v3.Text,
					Icon = v3.Icon,
					LayoutOrder = 2 + v4
				})))
			end
		end

		local v3 = {
			AnchorPoint = props.AnchorPoint,
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = props.Position,
			Size = 0,
			ZIndex = 2,
			key = "toolTip",
			Visible = 0
		}
		local size

		if v then
			size = UDim2.fromOffset(0, 50)
		else
			size = UDim2.fromOffset(0, 0)
		end

		v3.Size = size

		v3.Visible = props.Visible

		local children2 = { React.createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.5,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 0,
				key = "background"
			}, {
				React.createElement("UICorner", { key = "UICorner" }),
				React.createElement("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = Color3.fromRGB(255, 255, 255),
					key = "BorderStroke"
				})
			}) }

		local count = #children2
		local v4 = {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0, 1),
			key = "content"
		}

		local v5 = {
			React.createElement("UIPadding", {
				key = "UIPadding",
				PaddingBottom = UDim.new(0, v2),
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, v2)
			}),
			React.createElement("UIListLayout", {
				key = "UIListLayout",
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			React.createElement(TooltipHeader, { MaxSize = maxValue, Text = props.Header })
		}

		local v6 = #v5
		local v7

		if props.Subject == nil then
			v7 = false
		else
			v7 = React.createElement(TooltipSubject, {
				MaxSize = maxValue,
				Text = props.Subject,
				Divider = props.Content ~= nil
			})
		end

		if v7 then
			v5[v6 + 1] = v7
		end

		local v8 = #v5

		for k, child in children do
			v5[v8 + k] = child
		end

		children2[count + 1] = React.createElement("Frame", v4, v5)
		children2[count + 2] = React.createElement("ImageLabel", {
			Image = "http://www.roblox.com/asset/?id=9239716855",
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(14, 14, 64, 24),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 14, 1, 14),
			ZIndex = -1,
			key = "DropShadow"
		})

		return React.createElement("Frame", v3, children2)
	end
}