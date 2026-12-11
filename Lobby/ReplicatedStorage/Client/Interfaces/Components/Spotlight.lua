local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local SpotlightStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SpotlightStore)

local useEffect = React.useEffect
local createElement = React.createElement
local useRef = React.useRef

local function Spotlight(props)
	assert(props, "No props provided")
	assert(props.name, "No Name provided")

	local name = props.name
	local target = props.target
	local scale = props.scale or 1

	local btnRef = props.btnRef or useRef()

	useEffect(function()
		if not btnRef.current then
			return
		end

		local current = btnRef.current
		local parentChangedConnection = nil
		local mouseButton1UpConnection = nil

		local function onElement()
			local button = target or current.Parent

			if not (button and button:IsA("GuiButton")) then
				return
			end

			if mouseButton1UpConnection and mouseButton1UpConnection.Connected then
				mouseButton1UpConnection:Disconnect()
			end

			mouseButton1UpConnection = button.MouseButton1Up:Connect(function()
				if SpotlightStore.getState().selected == name then
					SpotlightStore.fire(name)
				end
			end)
		end

		if not target then
			parentChangedConnection = current:GetPropertyChangedSignal("Parent"):Connect(onElement)
		end

		onElement()

		SpotlightStore.add(name, current)

		return function()
			if parentChangedConnection and parentChangedConnection.Connected then
				parentChangedConnection:Disconnect()
			end

			if mouseButton1UpConnection and mouseButton1UpConnection.Connected then
				mouseButton1UpConnection:Disconnect()
			end

			SpotlightStore.remove(name)
		end
	end, {})

	if props.btnRef then
		return nil
	end

	return createElement("Frame", {
		Size = UDim2.fromScale(scale, scale),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Name = `SpotLight:{name}`,
		ref = btnRef
	})
end

return React.memo(Spotlight)