local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local SpriteSheet = require(script.Parent.SpriteSheet)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect

local v = { 17514815123 }

local function ActiveLoader(props)
	local visible = props.Visible
	local rotate = props.rotate ~= false

	local state, setState = React.useState(function()
		return typeof(visible) == "boolean" and visible
	end)

	if typeof(visible) == "table" then
		useReactBindings(function(p)
			setState(p)
		end, { visible }, {})
	end

	local rotation, v2 = useBinding(0)
	local merged = tbl.merge({}, props, {
		Rotation = rotation,
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		playing = state ~= false,
		looped = true,
		frameRate = props.frameRate or 28,
		sheets = props.sheets or {
			{ id = v[1], grid = Vector2.new(5, 5), size = Vector2.new(204, 204) }
		}
	})

	merged.rotate = nil
	merged.enabled = nil

	useEffect(function()
		if state and rotate then
			local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
				v2(rotation:getValue() + dt * 180)
			end)

			return function()
				renderSteppedConnection:Disconnect()
			end
		end
	end, { state, rotate })

	return createElement(SpriteSheet, merged, props.children)
end

local function Loader(p)
	if p.enabled == true then
		return createElement(ActiveLoader, p)
	end

	return nil
end

return Loader