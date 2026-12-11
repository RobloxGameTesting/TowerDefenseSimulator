local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local CutsceneStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.CutsceneStore)
local CutsceneSubtitleContent = require(script.Parent.Parent.Components.CutsceneSubtitleContent)
local React = require(ReplicatedStorage.Shared.UI.React)
local SubtitleStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SubtitleStore)
local usePropertyValue = require(ReplicatedStorage.Client.Interfaces.Hooks.usePropertyValue)

local useCharmSelector = require(Hooks.useCharmSelector)

local createElement = React.createElement
local memo = React.memo(function(p)
	local v = useCharmSelector(SubtitleStore.getDirectorPreviewEnabled, function(p2)
		return p2
	end)

	local v2 = useCharmSelector(CutsceneStore.getState, function(p2)
		return p2.aspectRatio or 7 / 3
	end)

	local v3 = usePropertyValue(p.screen, "AbsoluteSize")
	local state, setState = React.useState(0)

	React.useEffect(function()
		local function updateLetterboxSizes() -- 1 equivalent call inferred from this helper
			local x = v3.X
			local y = v3.Y
			local v4 = x / v2

			if y <= v4 then
				setState(y - math.abs(y - v4))
				return
			end

			setState(y - (y - v4))
		end

		updateLetterboxSizes() -- inferred equivalent call
		local viewportSizeChangedConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLetterboxSizes)

		return function()
			if viewportSizeChangedConnection and viewportSizeChangedConnection.Connected then
				viewportSizeChangedConnection:Disconnect()
			end
		end
	end, { v2, v3 })

	if v then
		return nil
	end

	return createElement(CutsceneSubtitleContent, {
		size = UDim2.fromScale(0.8, 0.5),
		position = UDim2.new(0.5, 0, 0, state),
		anchorPoint = Vector2.new(0.5, 1)
	})
end)

return function(p)
	return createElement(memo, p)
end