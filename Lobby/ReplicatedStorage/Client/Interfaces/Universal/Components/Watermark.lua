local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef

local color = Color3.new(1, 1, 1)
local function repeatTextUntilMax(value: string, value2: number?)
	local v = value2 or 1

	if #string.rep(value, v) >= 16000 then
		return string.rep(value, v - 1), v - 1
	end

	return repeatTextUntilMax(value, v + 1)
end

local function repeatTextUntilFullRow(p: string, state: Vector2, textSize: number, absoluteSize: Vector2, state2: number)
	local v = absoluteSize.Y - textSize

	if
		TextService:GetTextSize(
			string.rep(p .. " ", state2),
			18,
			Enum.Font.GothamBold,
			Vector2.new(absoluteSize.X, 10000)
		).Y <= v
		or state2 <= 1
	then
		return string.rep(p .. " ", state2), state2
	end

	return repeatTextUntilFullRow(p, state, textSize, absoluteSize, state2 - 1)
end

return function(p)
	local state, setState = useState(workspace.CurrentCamera.ViewportSize)

	useEffect(function()
		local viewportSizeChangedConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if state.X > workspace.CurrentCamera.ViewportSize.X then
				return
			end

			setState(workspace.CurrentCamera.ViewportSize)
		end)

		return function()
			if viewportSizeChangedConnection.Connected then
				viewportSizeChangedConnection:Disconnect()
			end
		end
	end, {})

	local v = {}

	for _ = 1, 4 do
		local state2, setState2 = useState(false)
		local v2 = p.Text .. " "
		local v3, v4

		if #string.rep(v2, 1) >= 16000 then
			v3 = string.rep(v2, 0)
			v4 = 0
		else
			v3, v4 = repeatTextUntilMax(v2, 2)
		end

		local state3, setState3 = useState(v3)
		local state4, setState4 = useState(v4)

		local v5 = {
			Size = UDim2.fromScale(1.25, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = state3,
			TextColor3 = color,
			TextSize = 18,
			TextStrokeTransparency = 1,
			TextTransparency = 0.925,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 9999,
			ClipsDescendants = true,
			AutoLocalize = false,
			[React.Change.AbsoluteSize] = function(p2)
				if state2 then
					return
				end

				setState2(true)
				local v5, v6 = repeatTextUntilFullRow(p.Text .. " ", state, p2.TextSize, p2.AbsoluteSize, state4)

				setState4(v6)
				setState3(v5)
			end
		}
		table.insert(v, createElement("TextLabel", v5))
	end

	return createElement("Frame", {
		Size = UDim2.fromScale(1, 1.25),
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromScale(0, -0.1),
		BackgroundTransparency = 1,
		ZIndex = 9999
	}, {
		listLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 0),
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		elements = React.createElement(React.Fragment, {}, v)
	})
end