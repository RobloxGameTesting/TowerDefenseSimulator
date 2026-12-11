local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect

local function toPercent(p: number, maxHealth: number?) -- 2 equivalent calls inferred from this helper
	if maxHealth and not (maxHealth <= 0) then
		return p / maxHealth
	end

	return 0
end

return function(props)
	local v, v2 = useBinding(props.health or props.maxHealth or 0)

	local v3, v4 = useTween(toPercent(v:getValue(), props.maxHealth), TweenInfo.new(0.25), true, true) -- inferred equivalent call
	local replicator = props.replicator

	useEffect(function()
		local connection = replicator:GetStateChangedSignal("Health"):Connect(function(p)
			if not p then
				return
			end

			v2((math.floor(p)))

			v4(toPercent(p, replicator.State.MaxHealth or props.maxHealth)) -- inferred equivalent call
		end)

		return function()
			connection:Disconnect()
		end
	end, { v })

	return createElement("BillboardGui", {
		Active = true,
		Brightness = 2,
		Size = UDim2.fromScale(1, 0.5),
		StudsOffsetWorldSpace = props.StudsOffsetWorldSpace or Vector3.new(0, 1.5, 0),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Adornee = props.adornee
	}, {
		progress = createElement("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.5,
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(1, 0.2),
			ZIndex = 2
		}, {
			bar = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(87, 211, 34),
				BorderSizePixel = 0,
				Size = v3:map(function(p: number)
					return UDim2.fromScale(p, 1)
				end)
			}),
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 2
			})
		}),
		textLabel = createElement("TextLabel", {
			FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
			Text = v:map(function(p)
				return `{p} / {props.maxHealth}`
			end),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.25),
			Size = UDim2.fromScale(2.5, 0.5)
		}, {
			uIStroke1 = createElement("UIStroke", { Thickness = 4, Transparency = 0.5 })
		})
	})
end