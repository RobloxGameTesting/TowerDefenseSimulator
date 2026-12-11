local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Components
local ui = ReplicatedStorage.Shared.UI
local Modules = ReplicatedStorage.Shared.Modules

require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewCrates)
require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local NewCrates = require(Modules.Asset.Handlers.NewCrates)
local React = require(ui.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local Fragment = React.Fragment
local createElement = React.createElement
local useCallback = React.useCallback
local useBinding = React.useBinding
local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef
local memo = React.memo

local useBindings = ReactFlow.useBindings

local ImageLabel = require(Components.ImageLabel)

local nameSet = {}
Color3.fromRGB(30, 30, 30)

local v = memo(function(props)
	local name = props.name

	local state, setState = useState(true)
	local state2, setState2 = useState(nil)

	useEffect(function()
		local thread = task.spawn(function()
			if not nameSet[name] then
				setState(true)
				nameSet[name] = true
			end

			local newCrates = NewCrates(name)
			local icon = newCrates.Preview and newCrates.Preview.Icon or newCrates.Icon

			if not icon then
				return
			end

			if typeof(icon) == "number" then
				icon = `rbxassetid://{icon}`
			end

			setState2(icon)
			setState(false)
		end)

		return function()
			task.cancel(thread)
		end
	end, { name })

	return createElement(ImageLabel, {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Position = props.Position or UDim2.new(0.5, 0, 0.5, 0),
		Size = props.Size or UDim2.fromScale(1, 1),
		ZIndex = props.ZIndex or 1,
		BackgroundColor3 = Color3.fromRGB(31, 31, 31),
		Visible = props.Visible,
		Image = state2 or "",
		ImageColor3 = props.ImageColor3 or Color3.fromRGB(255, 255, 255),
		ImageTransparency = props.ImageTransparency or 0,
		BackgroundTransparency = 1,
		ClipsDescendants = props.ClipsDescendants,
		imageLoading = state or state2 == nil,
		ScaleType = Enum.ScaleType.Fit
	}, {
		children = createElement(Fragment, nil, props.children or {})
	})
end)

return memo((memo(function(p)
	return createElement(v, p)
end)))