game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Components
local ui = ReplicatedStorage.Shared.UI
local Modules = ReplicatedStorage.Shared.Modules

local React = require(ui.React)
local Stickers = require(Modules.Asset.Handlers.Stickers)

local Fragment = React.Fragment
local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState
local memo = React.memo

local ImageLabel = require(Components.ImageLabel)

local nameSet = {}

local function StickerPreview(props)
	local name = props.name

	local state, setState = useState(true)
	local state2, setState2 = useState(nil)

	useEffect(function()
		local thread = task.spawn(function()
			if not nameSet[name] then
				setState(true)
				nameSet[name] = true
			end

			local stickers = Stickers(name)
			local v

			if typeof(stickers.Icon) == "number" then
				v = `rbxassetid://{stickers.Icon}`
			else
				v = stickers.Icon
			end

			setState2(v)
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
		BackgroundColor3 = Color3.fromRGB(31, 31, 31),
		Visible = props.Visible,
		Image = state2 or "",
		ImageColor3 = props.ImageColor3 or Color3.fromRGB(255, 255, 255),
		ImageTransparency = props.ImageTransparency or 0,
		BackgroundTransparency = 1,
		ClipsDescendants = props.ClipsDescendants,
		imageLoading = state or state2 == nil,
		ZIndex = props.ZIndex,
		ScaleType = props.ScaleType or Enum.ScaleType.Fit
	}, {
		children = createElement(Fragment, nil, props.children or {})
	})
end

return memo(StickerPreview)