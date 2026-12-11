local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Components

local React = require(ReplicatedStorage.Shared.UI.React)

local ImageLabel = require(Components.ImageLabel)

local useSound = require(Hooks.useSound)

local memo = React.memo
local Event = React.Event
local useState = React.useState
local createElement = React.createElement

local function MobileButton(props)
	local state, setState = useState(false)
	local v = useSound("Click")

	return createElement("ImageButton", {
		LayoutOrder = props.LayoutOrder,
		AnchorPoint = props.AnchorPoint,
		Visible = props.Visible ~= false,
		Position = props.Position or UDim2.new(1, -170, 1, -210),
		Size = props.Size or UDim2.fromOffset(100, 100),
		Image = `rbxassetid://{state and 80809386446021 or 115147425306157}`,
		ImageTransparency = 0.25,
		BackgroundTransparency = 1,
		[Event.MouseEnter] = function()
			setState(true)
		end,
		[Event.MouseLeave] = function()
			setState(false)
		end,
		[Event.MouseButton1Click] = function()
			v()

			if props.click then
				props.click()
			end
		end
	}, {
		image = createElement(ImageLabel, {
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = props.ImageColor3 or Color3.fromRGB(255, 255, 255),
			Image = typeof(props.Image) == "number" and `rbxassetid://{props.Image}` or props.Image
		})
	})
end

return memo(MobileButton)