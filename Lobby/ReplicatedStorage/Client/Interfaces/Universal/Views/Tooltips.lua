local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local mouse = Players.LocalPlayer:GetMouse()

local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local TooltipWindow = require(ReplicatedStorage.Client.Interfaces.Components.TooltipWindow)
local tooltipWindow = TooltipWindow.TooltipWindow

local NewTooltipStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.NewTooltipStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local joinBindings = React.joinBindings
local createElement = React.createElement
local useRef = React.useRef
local useEffect = React.useEffect
local useState = React.useState

local memo = React.memo(function(props)
	local element = props.Element
	local tooltip = props.Tooltip
	local visible = props.Visible

	local v, v2 = useReactBinding(Vector2.zero)
	local anchorPoint, v3 = useReactBinding(Vector2.zero)

	useReactBindings(function(vector2: Vector2)
		local vector2_2 = Vector2.new(0, 1)

		local x = vector2.X
		local y = vector2.Y
		local viewSizeX = mouse.ViewSizeX
		local viewSizeY = mouse.ViewSizeY

		local v4 = Vector2.new(element.AbsolutePosition.X, element.AbsolutePosition.Y) - GuiService:GetGuiInset()

		local v5 = x + v4.X

		if viewSizeX - 400 < v5 then
			vector2_2 += Vector2.new(1, 0)
		end

		local v6 = y + v4.Y

		if viewSizeY - 400 < v6 then
			vector2_2 += Vector2.new(0, 1)
		end

		v3(vector2_2)
	end, { v }, { element })

	useEffect(function()
		local mouseEnterConnection = element.MouseEnter:Connect(props.OnEnter)
		local mouseLeaveConnection = element.MouseLeave:Connect(props.OnLeave)

		local mouseMovedConnection = element.MouseMoved:Connect(function(p, p2)
			local v4 = p - element.AbsolutePosition.X
			local v5 = p2 - element.AbsolutePosition.Y

			v2(Vector2.new(v4, v5))
		end)

		return function()
			mouseEnterConnection:Disconnect()
			mouseLeaveConnection:Disconnect()
			mouseMovedConnection:Disconnect()
		end
	end, { element, visible })

	if visible then
		return createElement(tooltipWindow, {
			Visible = true,
			Header = tooltip.Header,
			Subject = tooltip.Subject,
			Content = tooltip.Content,
			AnchorPoint = anchorPoint,
			Position = joinBindings({ anchorPoint, v }):map(function(list)
				local v4, v5 = unpack(list)

				if not element then
					return UDim2.fromOffset(0, 0)
				end

				local vector2 = Vector2.new(10, 0)
				local guiInset = GuiService:GetGuiInset()

				local v6 = UDim2.fromOffset(element.AbsolutePosition.X, element.AbsolutePosition.Y) - UDim2.fromOffset(guiInset.X, guiInset.Y)

				if v4.X > 0 then
					vector2 *= Vector2.new(-1, 1)
				end

				if v4.Y > 0 then
					vector2 *= Vector2.new(1, -1)
				end

				return v6 + UDim2.fromOffset(v5.X + vector2.X, v5.Y + vector2.Y)
			end)
		})
	end

	return nil
end, function(data, data2): boolean
	return data.Element == data2.Element and data.Tooltip == data2.Tooltip and data.Visible == data2.Visible
end)

return function(_)
	local state, setState = useState("")

	local v = useRef(state)
	v.current = state

	local v2 = ReactCharm.useSignalState(NewTooltipStore.getState)
	local children = {}

	for _, v3 in pairs(v2) do
		children[v3.name] = createElement(memo, {
			Element = v3.element,
			Tooltip = v3.tooltip,
			UpdateTooltip = setState,
			Visible = state == v3.name,
			OnEnter = function()
				v.current = v3.name
				setState(v3.name)
			end,
			OnLeave = function()
				if v.current == v3.name then
					v.current = ""
					setState("")
				end
			end
		})
	end

	return createElement(
		"Frame",
		{
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1)
		},
		{
			content = React.createElement(React.Fragment, {}, children)
		}
	)
end