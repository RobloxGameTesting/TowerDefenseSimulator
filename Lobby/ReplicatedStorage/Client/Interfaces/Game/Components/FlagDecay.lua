local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect

local function getProgress(timeLeft: number?, lifeTime: number?) -- 2 equivalent calls inferred from this helper
	if timeLeft and lifeTime and not (lifeTime <= 0) then
		return timeLeft / lifeTime
	end

	return 0
end

return function(props)
	local replicator = props.replicator
	local v, v2 = useBinding(getProgress(props.timeLeft, props.lifeTime)) -- inferred equivalent call
	local v3, v4 = useTween(v:getValue(), TweenInfo.new(0.25), true, true)

	useEffect(function()
		local connection = replicator:GetStateChangedSignal("TimeLeft"):Connect(function()
			v2(getProgress(replicator.State.TimeLeft, props.lifeTime)) -- inferred equivalent call
			v4(v:getValue())
		end)

		return function()
			connection:Disconnect()
		end
	end, { v })

	return createElement("BillboardGui", {
		Active = true,
		Brightness = 2,
		Size = UDim2.fromScale(1, 1),
		StudsOffsetWorldSpace = Vector3.new(0, 3, 0),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Adornee = props.adornee
	}, {
		progress = createElement("Frame", {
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
				Size = v3:map(function(p: number)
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