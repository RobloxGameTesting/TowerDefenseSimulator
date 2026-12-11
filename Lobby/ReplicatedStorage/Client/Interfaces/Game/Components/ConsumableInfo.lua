local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)
local useEffect = React.useEffect
local createElement = React.createElement
local useBinding = React.useBinding
local joinBindings = React.joinBindings

return function(props)
	local replicator = props.replicator
	local v, v2 = useBinding(replicator:Get("Health") or 0)
	local v3, v4 = useBinding(replicator:Get("MaxHealth") or 1)
	local mapped = joinBindings({ v, v3 }):map(function(list)
		return list[1] / list[2]
	end)

	local v5, v6 = useTween(mapped:getValue(), TweenInfo.new(0.25), true, true)

	useEffect(function()
		local connection = replicator:GetStateChangedSignal("Health"):Connect(function(p: number)
			v2(p)
		end)

		local connection2 = replicator:GetStateChangedSignal("MaxHealth"):Connect(function(p: number)
			v4(p)
		end)

		return function()
			connection:Disconnect()
			connection2:Disconnect()
		end
	end, {})

	useReactBindings(function()
		v6(mapped:getValue())
	end, { mapped })

	return createElement("BillboardGui", {
		Active = true,
		Brightness = 2,
		Size = UDim2.fromScale(1, 1),
		StudsOffsetWorldSpace = props.offset,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Adornee = props.adornee
	}, {
		progress = createElement("Frame", {
			Visible = mapped:getValue() > 0,
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.5,
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(1, 0.1),
			ZIndex = 2
		}, {
			bar = createElement("Frame", {
				BackgroundColor3 = props.color3,
				BorderSizePixel = 0,
				Size = v5:map(function(p: number)
					return UDim2.fromScale(p, 1)
				end)
			}),
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 2
			})
		}),
		imageLabel = createElement("ImageLabel", {
			Image = `rbxthumb://type=AvatarHeadShot&id={props.ownerId}&w=150&h=150`,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = props.color3,
			BackgroundTransparency = 0.85,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.6, 0.6)
		}, {
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint"),
			uIStroke1 = createElement("UIStroke", { Color = props.color3, Thickness = 2 })
		})
	})
end