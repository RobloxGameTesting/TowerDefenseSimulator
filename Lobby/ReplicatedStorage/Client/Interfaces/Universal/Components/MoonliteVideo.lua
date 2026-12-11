local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function finitePositive(p: number): boolean -- 8 equivalent calls inferred from this helper
	return p > 0 and p == p and p < 1e999
end

local function sizeFor(current: Vector2, current2: Vector2, current3: string?)
	if current3 ~= "Stretch" and finitePositive(current.X) and finitePositive(current.Y) then -- inferred equivalent call
		if finitePositive(current2.X) then -- inferred equivalent call
			if not finitePositive(current2.Y) then -- inferred equivalent call
				current2 = Vector2.new(16 / 9, 1)
			end
		else
			current2 = Vector2.new(16 / 9, 1)
		end

		local v = current2.X / current2.Y
		local v2 = current.X
		local v3 = current.X / v

		if current3 == "Cover" and v3 < current.Y or current3 ~= "Cover" and current.Y < v3 then
			v2 = current.Y * v
			v3 = current.Y
		end

		return UDim2.fromOffset(math.round(v2), (math.round(v3)))
	end

	return UDim2.fromScale(1, 1)
end

local function MoonliteVideo(props)
	local ref = React.useRef(Vector2.zero)
	local ref2 = React.useRef(Vector2.new(props.aspectRatio or 16 / 9, 1))
	local ref3 = React.useRef(props.fit)
	ref3.current = props.fit

	local state, setState = React.useState(UDim2.fromScale(1, 1))
	local state2, setState2 = React.useState(false)
	local zIndex = props.zIndex or 1
	local v = React.useCallback(function()
		setState(sizeFor(ref.current, ref2.current, ref3.current))
	end, { setState })
	React.useEffect(function()
		v()
	end, { props.fit or "Contain", v })
	local ref4 = React.useCallback(function(p)
		props.onVideoRef(p)

		if not p then
			setState2(false)

			return
		end

		local resolution = p.Resolution

		if finitePositive(resolution.X) and finitePositive(resolution.Y) then -- inferred equivalent call
			ref2.current = resolution
		end

		setState2(p.IsLoaded)
		v()
	end, { props.onVideoRef, setState2, v })
	local v2 = {
		ref = React.useCallback(function(p)
			if p then
				ref.current = p.AbsoluteSize
				v()
			end
		end, { v }),
		Name = props.name or "MoonliteVideo",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = state2 and 0 or 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = false,
		ZIndex = zIndex,
		[React.Change.AbsoluteSize] = function(p)
			ref.current = p.AbsoluteSize
			v()
		end
	}
	local v3 = {
		Video = createElement("VideoFrame", {
			ref = ref4,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = state,
			BackgroundColor3 = Color3.new(),
			BorderSizePixel = 0,
			Video = props.assetId,
			Volume = props.volume or 1,
			Looped = props.looped == true,
			Playing = false,
			Visible = state2,
			ZIndex = zIndex + 1,
			[React.Change.Resolution] = function(p)
				local resolution = p.Resolution

				if finitePositive(resolution.X) and finitePositive(resolution.Y) then -- inferred equivalent call
					ref2.current = resolution
					v()
				end
			end,
			[React.Change.IsLoaded] = function(p)
				setState2(p.IsLoaded)
			end
		}),
		Overlay = 0
	}
	local overlay

	if props.overlayText then
		overlay = createElement("TextLabel", {
			Name = "VideoOverlay",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.04),
			Size = UDim2.new(0.9, 0, 0, 44),
			BackgroundTransparency = 1,
			Text = props.overlayText,
			TextColor3 = Color3.fromRGB(255, 65, 65),
			TextStrokeColor3 = Color3.new(),
			TextStrokeTransparency = 0,
			Font = Enum.Font.GothamBold,
			TextScaled = true,
			ZIndex = zIndex + 3
		})
	end

	v3.Overlay = overlay
	return createElement("Frame", v2, v3)
end

return { Component = MoonliteVideo, SizeFor = sizeFor }