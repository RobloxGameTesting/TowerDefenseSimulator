local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewTooltipStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.NewTooltipStore)
local React = require(ReplicatedStorage.Shared.UI.React)

local useEffect = React.useEffect
local useRef = React.useRef

local function Tooltip(tooltip)
	local ref = useRef()
	useEffect(function()
		local current = ref.current

		if current and not tooltip.Disabled then
			NewTooltipStore.addOrUpdate({
				name = tooltip.Name,
				element = current,
				tooltip = tooltip
			})

			return function()
				NewTooltipStore.remove(tooltip.Name)
			end
		end

		return nil
	end, { ref.current, tooltip })
	return React.createElement("Frame", {
		key = tooltip.Name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 9999,
		ref = ref
	})
end

return Tooltip