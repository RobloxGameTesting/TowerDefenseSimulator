local RunService = game:GetService("RunService")
local ultimatelist = script:FindFirstAncestor("ultimate-list")

require(ultimatelist.DataSources)
require(ultimatelist.Dimensions)
local React = require(ultimatelist.Parent.React)
local ReactBindingsRenderer = require(ultimatelist.Renderers.ReactBindingsRenderer)
local ReactStateRenderer = require(ultimatelist.Renderers.ReactStateRenderer)
require(ultimatelist.Renderers)
local createVirtualizedListController = require(ultimatelist.createVirtualizedListController)
local exhaustiveMatch = require(ultimatelist.Util.exhaustiveMatch)

local createElement = React.createElement

local function ScrollingFrame(props)
	local virtualizedListController = React.useState(function()
		return createVirtualizedListController(props.dataSource, props.dimensions, props.direction)
	end)

	React.useEffect(function()
		return function()
			return virtualizedListController.destroy()
		end
	end, {})

	local canvasSize, v = React.useBinding(virtualizedListController.getCanvasSize())
	local v2, v3 = React.useBinding(Vector2.zero)
	local scrollAxisBinding, v4 = React.useBinding(0)

	React.useEffect(function()
		return virtualizedListController.bindToUpdate(function()
			v(virtualizedListController.getCanvasSize())
		end)
	end, {})

	local v5 = React.useCallback(function(p)
		v3(p.AbsoluteWindowSize)
		virtualizedListController.setWindowSize(p.AbsoluteWindowSize)

		if props.onAbsoluteWindowSizeChanged ~= nil then
			props.onAbsoluteWindowSizeChanged(p.AbsoluteWindowSize)
		end
	end, { props.direction, props.onAbsoluteWindowSizeChanged })

	local v6 = React.useCallback(function(p)
		local v6

		if props.direction == "x" then
			v6 = p.CanvasPosition.X
		elseif props.direction == "y" then
			v6 = p.CanvasPosition.Y
		else
			v6 = exhaustiveMatch(props.direction)
		end

		RunService.Heartbeat:Once(function()
			virtualizedListController.setScrollAxis(v6)
			v4(v6)

			if props.onScrollAxisChanged ~= nil then
				props.onScrollAxisChanged(v6)
			end
		end)
	end, { props.direction, props.onScrollAxisChanged })

	React.useEffect(function()
		virtualizedListController.setDataSource(props.dataSource)
	end, { props.dataSource })

	React.useEffect(function()
		virtualizedListController.setDimensions(props.dimensions)
	end, { props.dimensions })

	local v7 = {
		Size = UDim2.fromScale(1, 1),
		CanvasSize = canvasSize,
		[React.Change.AbsoluteWindowSize] = v5,
		[React.Change.CanvasPosition] = v6,
		[React.Tag] = props.tag,
		ref = props.scrollingFrameRef
	}

	if props.native ~= nil then
		for k, v8 in props.native do
			if v7[k] ~= nil then
				error(`{k} is already used by UltimateList`)
			end

			v7[k] = v8
		end
	end

	local v8 = { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }
	local v9 = {
		ScrollingFrame = createElement("ScrollingFrame", v7),
		RendererOverlay = 0
	}

	local v10 = {
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Size = v2:map(function(vector2: Vector2)
			return UDim2.fromOffset(vector2.X, vector2.Y)
		end),
		ZIndex = 2
	}
	local renderer

	if props.renderer.type == "byState" then
		renderer = createElement(ReactStateRenderer, {
			virtualizedListController = virtualizedListController,
			config = props.renderer.config,
			dimensions = props.dimensions,
			direction = props.direction,
			callback = props.renderer.callback,
			getKey = props.getKey,
			scrollAxisBinding = scrollAxisBinding
		})
	elseif props.renderer.type == "byBinding" then
		renderer = createElement(ReactBindingsRenderer, {
			virtualizedListController = virtualizedListController,
			scrollAxisBinding = scrollAxisBinding,
			dimensions = props.dimensions,
			direction = props.direction,
			callback = props.renderer.callback,
			getKey = props.getKey
		})
	else
		renderer = exhaustiveMatch(props.renderer.type)
	end

	v9.RendererOverlay = createElement("Frame", v10, { Renderer = renderer })
	return createElement("Frame", v8, v9)
end

return ScrollingFrame