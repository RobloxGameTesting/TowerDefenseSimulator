local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local module = require("../Components/LiveEventDisplay")
local module2 = require("../../Hooks/useFFlag")
local module3 = require("../../Hooks/useTagged")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useEffect = React.useEffect
local useBinding = React.useBinding
local memo = React.memo(function()
	local v = module3("LiveEventDisplay")
	local eventId = module2("live_event.eventId", "4431083314408587881")
	local eventTitle = module2("live_event.title", "Live Event")
	local eventImageId = module2("live_event.imageId", 100669068520755)
	local v2 = tonumber(module2("live_event.timestamp", 1759593600)) or 0
	local enabled = module2("live_event.displayEnabled", true)
	local bottomTextVisible = module2("live_event.bottomTextVisible", true)

	if enabled then
		if eventId == "" then
			enabled = false
		else
			enabled = v2 > 0
		end
	end

	local eventTimeLeft, v3 = useBinding(0)

	useEffect(function()
		local renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local v4 = v2 - workspace:GetServerTimeNow()
			v3((math.max(0, v4)))
		end)

		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { v2 })

	local function createDisplay(instance)
		if instance:FindFirstChild("Back") then
			instance.Back.Enabled = enabled
		end

		return createElement("SurfaceGui", {
			Adornee = instance,
			Face = Enum.NormalId.Front,
			ResetOnSpawn = false,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			PixelsPerStud = 20,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Enabled = enabled
		}, {
			Display = createElement(module, {
				eventTitle = eventTitle,
				eventImageId = eventImageId,
				eventTimeLeft = eventTimeLeft,
				eventId = eventId,
				bottomTextVisible = bottomTextVisible
			})
		})
	end

	local v4 = {}

	for _, v5 in v do
		table.insert(v4, createDisplay(v5))
	end

	return createElement(React.Fragment, {}, v4)
end)

return function()
	if workspace.Type.Value == "Lobby" then
		return createElement(memo)
	end

	return nil
end