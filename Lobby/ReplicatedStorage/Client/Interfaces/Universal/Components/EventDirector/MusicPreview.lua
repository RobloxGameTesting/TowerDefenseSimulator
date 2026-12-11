local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Controls = require(script.Parent.Controls)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function stopPreview(current) -- 2 equivalent calls inferred from this helper
	current:Stop()
	current:Play("")
end

local function MusicPreview(p)
	local state, setState = React.useState(false)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	React.useEffect(function()
		if not (state and ref.current) then
			return
		end

		if p.track ~= "" and ref2.current ~= p.track then
			ref.current:Play(p.track)
			ref2.current = p.track
		end
	end, { state, p.track })

	React.useEffect(function()
		return function()
			if ref.current and ref2.current then
				stopPreview(ref.current) -- inferred equivalent call
			end

			ref.current = nil
			ref2.current = nil
		end
	end, {})

	return createElement(Controls.Button, {
		text = state and "Stop preview" or "Preview",
		selected = state,
		disabled = p.track == "",
		order = p.order,
		onActivated = function()
			if state then
				if ref.current and ref2.current then
					stopPreview(ref.current) -- inferred equivalent call
				end

				ref.current = nil
				ref2.current = nil
				setState(false)
			else
				local MusicController = require(ReplicatedStorage.Client.Controllers.Shared.MusicController)

				local controller = MusicController.CreateController("EventDirectorPreview", nil, "Music")
				controller:Play(p.track)
				ref.current = controller
				ref2.current = p.track
				setState(true)
			end
		end
	})
end

return MusicPreview