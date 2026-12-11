local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useRef = React.useRef
local useState = React.useState
local useEffect = React.useEffect
local createElement = React.createElement

local CaptureEditor = require(ReplicatedStorage.Client.Controllers.Shared.DebugController.Tools.CaptureEditor)
require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local color = Color3.new(1000, 1000, 1000)

return function(props)
	local v = props.Animate == nil or props.Animate
	local target = props.Target
	local color2 = props.Color

	local v2 = props.Visible == nil or props.Visible
	local v3 = if props.ShowFill == nil then v2 else props.ShowFill

	local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	local v4 = useRef(color)
	local v5 = useRef(nil)

	if target then
		v5.current = target
	else
		if props.ShouldDeselect then
			v5.current = nil
		end

		v2 = false
	end

	local fillTransparency, outlineTransparency

	if v then
		local v6
		fillTransparency, v6 = useTween(1, tweenInfo, true, true)
		local v7
		outlineTransparency, v7 = useTween(1, tweenInfo, true, true)

		v7(v2 and 0 or 1)
		v6(v2 and v3 and 0.6 or 1)
	else
		fillTransparency = v2 and v3 and 0.6 or 1
		outlineTransparency = v2 and 0 or 1
	end

	if color2 and v2 then
		v4.current = color2
	end

	if CaptureEditor.toggleHighlights and CaptureEditor.toggleHighlights:get() then
		return
	end

	return createElement("Highlight", {
		Name = props.Name or "ModelSelection",
		OutlineColor = v4.current,
		FillColor = v4.current,
		FillTransparency = fillTransparency,
		OutlineTransparency = outlineTransparency,
		Adornee = v5.current
	})
end