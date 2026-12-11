local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	local children = {}

	for i = 1, #p.text do
		local random = Random.new()
		local lastTime = tick()

		local v, v2 = React.useBinding(Vector2.new())
		local rotation, v3 = React.useBinding(0)
		local textColor, v4 = React.useBinding(Color3.fromRGB(255, 255, 255))

		React.useEffect(function()
			local heartbeatConnection = RunService.Heartbeat:Connect(function()
				if tick() - lastTime > 0.03 then
					v3(random:NextNumber(-20, 20))
					v2(Vector2.new(random:NextNumber(-3, 3), random:NextNumber(-3, 3)))

					if math.random(1, 10) == 1 then
						v4(Color3.fromRGB(
							random:NextNumber(0, 255),
							random:NextNumber(0, 255),
							random:NextNumber(0, 255)
						))
					else
						v4(Color3.fromRGB(255, 255, 255))
					end

					lastTime = tick()
				end
			end)

			return function()
				heartbeatConnection:Disconnect()
			end
		end, {})

		local v5 = string.sub(p.text, i, i)

		if v5 == " " then
			children[" " .. i] = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(5, 5),
				LayoutOrder = i
			}, {
				uIScale = createElement("UIScale", {
					Scale = p.scale or 1
				})
			})
		end

		children[v5 .. i] = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = string.upper(v5),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 25,
			TextTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.new(0, 5, 1, 5),
			Size = UDim2.fromOffset(0, 25),
			LayoutOrder = i
		}, {
			uIScale = createElement("UIScale", {
				Scale = p.scale or 1
			}),
			waveLabel = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = string.upper(v5),
				TextColor3 = textColor,
				TextSize = 25,
				TextXAlignment = Enum.TextXAlignment.Left,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Rotation = rotation,
				Position = v:map(function(p2)
					return UDim2.new(0.5, p2.X, 0.5, p2.Y)
				end),
				Size = UDim2.fromScale(1, 1)
			}, {
				uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
			})
		})
	end

	return React.createElement(React.Fragment, nil, children)
end