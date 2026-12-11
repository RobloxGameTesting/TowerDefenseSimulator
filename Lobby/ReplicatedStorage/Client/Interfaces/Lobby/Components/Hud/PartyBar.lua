local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local HudPartyMember = require(script.Parent.HudPartyMember)

local Fragment = React.Fragment
local createElement = React.createElement

local function PartyBar(props)
	local visible = props.Visible ~= false
	local phone = props.phone == true
	local v = props.layout == "vertical"
	local v2 = phone and not v and 0.7 or 1
	local clone = table.clone(props.members or {})
	local leader = props.leader
	local v3 = clone[1] == nil

	if v3 and Players.LocalPlayer then
		clone[1] = Players.LocalPlayer
	end

	local v4

	if props.showAddButton == nil then
		if #clone < 4 then
			v4 = clone[1] == Players.LocalPlayer
		else
			v4 = false
		end
	else
		v4 = props.showAddButton
	end

	local v5 = #clone + (v4 and 1 or 0)
	local total = 0
	local children = {}

	for k, v6 in clone do
		local v7 = k == 1
		local glow

		if v7 then
			if v6 == leader then
				glow = not v3
			else
				glow = false
			end
		else
			glow = v7
		end

		local v8 = (v7 and 50 or 40) * v2

		if v then
			k = v5 - k + 1
		end

		total += v8
		local formatted = `Member_{v6.UserId}`
		local v9 = {
			LayoutOrder = k,
			Size = UDim2.fromOffset(v8, v8),
			Visible = visible,
			ZIndex = 0,
			clicked = 0,
			glow = 0,
			glowColor = 0,
			icon = 0,
			interactive = 0,
			name = 0,
			strokeColor = 0
		}
		local zIndex

		if props.ZIndex then
			zIndex = props.ZIndex + 1
		end

		v9.ZIndex = zIndex
		v9.clicked = props.clicked
		v9.glow = glow
		local glowColor

		if glow then
			glowColor = Color3.fromRGB(62, 255, 85)
		else
			glowColor = Color3.fromRGB(0, 170, 255)
		end

		v9.glowColor = glowColor
		v9.icon = `rbxthumb://type=AvatarHeadShot&id={v6.UserId}&w=180&h=180`
		v9.interactive = props.interactive
		v9.name = v6.Name
		local strokeColor

		if glow then
			strokeColor = Color3.fromRGB(85, 255, 127)
		else
			strokeColor = Color3.fromRGB(0, 170, 255)
		end

		v9.strokeColor = strokeColor
		children[formatted] = createElement(HudPartyMember, v9)
	end

	if v4 then
		local v6 = v2 * 40
		total += v6
		local v7 = {
			LayoutOrder = v and 1 or v5,
			Size = UDim2.fromOffset(v6, v6),
			Visible = visible,
			ZIndex = 0,
			clicked = 0,
			icon = 16885338903,
			iconSize = 0,
			interactive = 0,
			strokeColor = 0
		}
		local zIndex

		if props.ZIndex then
			zIndex = props.ZIndex + 1
		end

		v7.ZIndex = zIndex
		v7.clicked = props.clicked

		v7.iconSize = UDim2.fromScale(0.5, 0.5)
		v7.interactive = props.interactive
		v7.strokeColor = Color3.fromRGB(255, 255, 255)
		children.Add = createElement(HudPartyMember, v7)
	end

	if v and v5 > 1 then
		total += (v5 - 1) * 8
	end

	local v6 = {
		AnchorPoint = props.AnchorPoint,
		AutomaticSize = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 1,
		BorderColor3 = 0,
		LayoutOrder = 0,
		Position = 0,
		Size = 0,
		ZIndex = 0
	}
	local automaticSize

	if v then
		automaticSize = Enum.AutomaticSize.None
	else
		automaticSize = Enum.AutomaticSize.Y
	end

	v6.AutomaticSize = automaticSize
	v6.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	v6.BorderColor3 = Color3.fromRGB(27, 42, 53)
	v6.LayoutOrder = props.LayoutOrder or 2
	local position = props.Position

	if not position then
		if v then
			position = UDim2.fromScale(0, 0)
		else
			position = UDim2.new(1, phone and -15 or 20, 0, 0)
		end
	end

	v6.Position = position

	local size = props.Size

	if not size then
		if v then
			size = UDim2.fromOffset(54, total + 16)
		else
			size = UDim2.fromScale(0, 1)
		end
	end

	v6.Size = size

	v6.ZIndex = props.ZIndex
	local fillDirection

	if v then
		fillDirection = Enum.FillDirection.Vertical
	else
		fillDirection = Enum.FillDirection.Horizontal
	end

	local horizontalAlignment

	if v then
		horizontalAlignment = Enum.HorizontalAlignment.Center
	else
		horizontalAlignment = Enum.HorizontalAlignment.Left
	end

	return createElement("Frame", v6, {
		Layout = createElement("UIListLayout", {
			FillDirection = fillDirection,
			HorizontalAlignment = horizontalAlignment,
			Padding = UDim.new(0, v and 8 or 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		Members = createElement(Fragment, {}, children)
	})
end

return React.memo(PartyBar)