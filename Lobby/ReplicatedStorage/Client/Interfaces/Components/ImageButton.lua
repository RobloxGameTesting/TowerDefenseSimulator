local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI

local React = require(ui.React)
local Event = React.Event

local Fragment = React.Fragment
local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useRef = React.useRef

local Loader = require(ReplicatedStorage.Client.Interfaces.Components.Loader)

local function ImageLabel(data)
	local image = data.Image
	local disableSpinner = data.disableSpinner == true
	local state, setState = useState(false)
	local ref = useRef()

	if data.imageLoading == true then
		state = state or data.imageLoading
	end

	useEffect(function()
		local current = ref.current

		if not current then
			return
		end

		local thread = nil
		local v = true

		if state then
			thread = task.spawn(function()
				while v and not current.IsLoaded do
					task.wait(0.1)
				end

				setState(false)
				thread = nil
			end)
		end

		setState(state)

		return function()
			v = false

			if thread then
				pcall(task.cancel, thread)
			end
		end
	end, { ref, image })

	local v = {
		AnchorPoint = data.AnchorPoint,
		Position = data.Position,
		Size = data.Size,
		SizeConstraint = data.SizeConstraint,
		BackgroundColor3 = data.BackgroundColor3,
		BackgroundTransparency = data.BackgroundTransparency,
		BorderSizePixel = data.BorderSizePixel,
		BorderColor3 = data.BorderColor3,
		Active = data.Active,
		LayoutOrder = data.LayoutOrder,
		ZIndex = data.ZIndex,
		Rotation = data.Rotation,
		Image = image,
		ImageColor3 = data.ImageColor3,
		ImageRectOffset = data.ImageRectOffset,
		ImageRectSize = data.ImageRectSize,
		ImageTransparency = data.ImageTransparency,
		ScaleType = data.ScaleType,
		SliceCenter = data.SliceCenter,
		SliceScale = data.SliceScale,
		TileSize = data.TileSize,
		ResampleMode = data.ResampleMode,
		ClipsDescendants = data.ClipsDescendants,
		Visible = data.Visible,
		ref = ref,
		[Event.MouseButton1Down] = data[Event.MouseButton1Down],
		[Event.MouseButton1Up] = data[Event.MouseButton1Down],
		[Event.MouseEnter] = data[Event.MouseEnter],
		[Event.MouseLeave] = data[Event.MouseLeave]
	}
	local loader

	if not (disableSpinner == true or not state) then
		loader = createElement(Loader, {
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			Visible = data.Visible == nil or data.Visible
		})
	end

	return createElement("ImageButton", v, {
		loader = loader,
		children = createElement(Fragment, {}, data.children or {})
	})
end

return ImageLabel