local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local RichText = require(ReplicatedStorage.Shared.UI.Components.RichText)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef
local memo = React.memo
local Fragment = React.Fragment

local v = {}

Scheduler.add("ReactAnimatedRichText", RunService.Heartbeat, function(p)
	for k, v2 in v do
		if v2 then
			k:Step(p)
		end
	end
end)

local function RichTextComponent(props)
	local ref = useRef()
	local v2 = useRef()
	local v3 = useRef(0)

	local playing = props.Playing ~= false
	local particleScale = props.ParticleScale
	local animated = props.Animated ~= false
	local centered = props.Centered ~= false
	local noStroke = props.NoStroke == true
	local topAligned = props.TopAligned == true

	local maxVisibleGraphemes = props.MaxVisibleGraphemes or -1
	local text = props.Text or "Hello World!"

	local fontSize = props.FontSize

	useEffect(function()
		if v2.current then
			v2.current:SetText(text)
			v2.current:Step(0)
		end
	end, { text, v2 })

	useEffect(function()
		if v2.current and maxVisibleGraphemes then
			v2.current:SetMaxVisibleGraphemes(maxVisibleGraphemes)
		end
	end, { maxVisibleGraphemes, v2 })

	useEffect(function()
		if not ref.current then
			return
		end

		local descendantAddedConnection = nil
		local current = RichText({
			textScale = 1,
			textSettings = { FontSize = fontSize },
			animate = animated,
			centered = centered,
			topAligned = topAligned,
			particleScale = particleScale,
			text = text,
			Parent = ref.current
		})

		v2.current = current

		if animated then
			v[current] = true
		end

		if noStroke then
			descendantAddedConnection = current._container.DescendantAdded:Connect(function(uiStroke)
				if uiStroke:IsA("UIStroke") then
					uiStroke:Destroy()
				end
			end)

			for _, uiStroke in ipairs(current._container:GetDescendants()) do
				if uiStroke:IsA("UIStroke") then
					uiStroke:Destroy()
				end
			end
		end

		return function()
			v[current] = nil
			current:Destroy()

			if descendantAddedConnection then
				descendantAddedConnection:Disconnect()
			end

			if v2.current == current then
				v2.current = nil
			end
		end
	end, { ref, animated, fontSize, noStroke })

	useEffect(function()
		local current = v2.current

		if current then
			v[current] = playing

			if not playing then
				current:ClearParticles()
			end
		end
	end, { ref, animated, fontSize, noStroke, playing })

	return createElement("Frame", {
		Size = props.Size,
		AutomaticSize = props.AutomaticSize,
		LayoutOrder = props.LayoutOrder,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		ZIndex = props.ZIndex,
		BackgroundTransparency = 1,
		Name = "RichTextContainer",
		ref = ref,
		[React.Change.AbsoluteSize] = function()
			if not (ref.current and v2.current and v3.current ~= ref.current.AbsoluteSize.Y) then
				return
			end

			v3.current = ref.current.AbsoluteSize.Y
			v2.current:Step(0)
		end
	}, {
		content = createElement(Fragment, nil, props.children or {})
	})
end

return memo(RichTextComponent)