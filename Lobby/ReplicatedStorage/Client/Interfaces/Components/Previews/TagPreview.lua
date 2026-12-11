local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Components
local ui = ReplicatedStorage.Shared.UI
local Modules = ReplicatedStorage.Shared.Modules

local React = require(ui.React)
local NewTags = require(Modules.Asset.Handlers.NewTags)

local Fragment = React.Fragment
local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState
local memo = React.memo

local ImageLabel = require(Components.ImageLabel)
local Loader = require(Components.Loader)
local RichText = require(Components.RichText)

local UserId = Players.LocalPlayer.UserId

local nameSet = {}

local function TagPreview(props)
	local name = props.name

	local state, setState = useState(true)
	local state2, setState2 = useState("")

	useEffect(function()
		local thread = task.spawn(function()
			if not nameSet[name] then
				setState(true)
				nameSet[name] = true
			end

			setState2("")

			local newTags = NewTags(name)

			if newTags then
				local text = props.text or name
				local effect = (newTags.Effect or name):lower()
				setState2(`<{effect}>{text}</{effect}>`)
			end

			setState(false)
		end)

		return function()
			task.cancel(thread)
		end
	end, { name, props.text })

	return createElement("CanvasGroup", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		Size = props.Size or UDim2.fromScale(1, 1),
		ZIndex = props.ZIndex,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		GroupTransparency = props.ImageTransparency,
		BorderSizePixel = 0,
		Visible = props.Visible,
		ClipsDescendants = props.ClipsDescendants
	}, {
		text = createElement(RichText, {
			Size = props.tagSize or UDim2.fromScale(0.8, 0.18),
			Position = props.tagPosition or UDim2.fromScale(0.5, 0.2),
			AnchorPoint = props.tagAnchorPoint or Vector2.new(0.5, 0.5),
			Playing = props.playing,
			Text = state2
		}),
		player = props.showPlayer ~= false and createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromScale(1, 0.75),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			Image = `rbxthumb://type=AvatarHeadShot&id={UserId}&w=420&h=420`,
			ZIndex = 9999
		}),
		children = createElement(Fragment, nil, props.children or {}),
		loader = state and createElement(Loader, {
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.2, 0.2),
			BackgroundTransparency = 1,
			Visible = true
		}) or nil
	})
end

return memo(TagPreview)