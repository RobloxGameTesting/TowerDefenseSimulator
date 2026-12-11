local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)

local QuickCmdButton = require(script.Parent.QuickCmdButton)
local QuickCmdInput = require(script.Parent.QuickCmdInput)

local createElement = React.createElement

local v = {
	{
		name = "Time Scale",
		type = "input",
		withState = function()
			return useGameStateValue("TimeScale", 1), function(p: string)
				local v = tonumber(p)

				if not v or v ~= v or v < 0 then
					return
				end

				executeCmd("SetOption", "Timescale", (math.min(v, 10)))
			end
		end
	},
	{
		name = "God",
		type = "action",
		withState = function()
			local v = useSandboxOption("Invincible", false)

			return v, function()
				executeCmd("ToggleOption", "Invincible", not v)
			end
		end
	},
	{
		name = "Inf Money",
		type = "action",
		withState = function()
			local v = useSandboxOption("InfiniteCash", false)

			return v, function()
				executeCmd("ToggleOption", "InfiniteCash", not v)
			end
		end
	},
	{
		name = "Sell All",
		type = "action",
		withState = function()
			return nil, function()
				executeCmd("SellTowers")
			end
		end
	},
	{
		name = "Toggle Music",
		type = "action",
		withState = function()
			local v = useSandboxOption("MusicEnabled", false)

			return v, function()
				executeCmd("ToggleOption", "MusicEnabled", not v)
			end
		end
	},
	{
		name = "Cancel Timer",
		type = "action",
		withState = function()
			return nil, function()
				executeCmd("CancelTimer")
			end
		end
	}
}

local function convertValue(p) -- 2 equivalent calls inferred from this helper
	if typeof(p) ~= "boolean" then
		return p
	end

	return if p then "ON" else "OFF"
end

function executeCmd(p: string, ...)
	NewNetwork.Channel("Sandbox"):fireServer(p, ...)
end

function useSandboxOption(p: string, p2)
	local v2 = useGameStateValue("SandboxOptions", {})[p]

	return if v2 == nil then p2 else v2
end

return function()
	local v2 = {}

	for k, v3 in v do
		local v4, clicked = v3.withState()
		local v5

		if v3.type == "action" then
			local v6 = convertValue(v4) -- inferred equivalent call
			local typeName = typeof(v6)

			if typeName ~= "string" and v6 ~= nil then
				assert(
					false,
					`Unexpected value for quick-action: expected "string?" got "{typeName}". Try a quick-input instead!`
				)
			end

			local v7 = { layoutOrder = k, clicked = clicked, displayText = 0 }
			local displayText

			if v4 == nil then
				displayText = v3.name
			else
				displayText = `{v3.name}: {v6}`
			end

			v7.displayText = displayText
			v5 = createElement(QuickCmdButton, v7)
		else
			v5 = createElement(QuickCmdInput, {
				layoutOrder = k,
				displayText = `{v3.name}:`,
				state = convertValue(v4), -- inferred equivalent call
				changed = function(p)
					clicked(p)
				end
			})
		end

		v2[v3.name] = v5
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		BackgroundColor3 = Color3.fromRGB(30, 30, 30),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.new(1, -8, 1, -8),
		Size = UDim2.new(0.25, 0, 0, 256)
	}, {
		list = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Wraps = true
		}),
		content = createElement(React.Fragment, {}, v2)
	})
end