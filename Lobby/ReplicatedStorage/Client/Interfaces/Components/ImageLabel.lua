local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI

local React = require(ui.React)
local Change = React.Change

local Fragment = React.Fragment
local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useRef = React.useRef

local Loader = require(ReplicatedStorage.Client.Interfaces.Components.Loader)

local function ImageLabel(props)
	local image = typeof(props.Image) == "number" and `rbxassetid://{props.Image}` or props.Image
	local disableSpinner = props.disableSpinner == true
	local state, setState = useState(false)
	local ref = useRef()

	useEffect(function()
		local current = ref.current

		if not current or disableSpinner then
			return
		end

		local v = true
		local thread = nil

		thread = task.spawn(function()
			if current.IsLoaded then
				return
			end

			setState(true)

			while v and not current.IsLoaded do
				task.wait()
			end

			setState(false)
			thread = nil
		end)

		return function()
			v = false

			if thread then
				pcall(task.cancel, thread)
			end
		end
	end, { ref, image, disableSpinner })

	local v = {
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Size = props.Size,
		SizeConstraint = props.SizeConstraint,
		BackgroundColor3 = props.BackgroundColor3,
		BackgroundTransparency = props.BackgroundTransparency,
		BorderSizePixel = props.BorderSizePixel,
		BorderColor3 = props.BorderColor3,
		Active = props.Active,
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex,
		Image = image,
		ImageColor3 = props.ImageColor3,
		ImageRectOffset = props.ImageRectOffset,
		ImageRectSize = props.ImageRectSize,
		ImageTransparency = props.ImageTransparency,
		Rotation = props.Rotation,
		ScaleType = props.ScaleType,
		SliceCenter = props.SliceCenter,
		SliceScale = props.SliceScale,
		TileSize = props.TileSize,
		ResampleMode = props.ResampleMode,
		ClipsDescendants = props.ClipsDescendants,
		Visible = props.Visible,
		ref = ref
	}
	local loader

	if not (disableSpinner == true or not state) then
		loader = createElement(Loader, {
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			Visible = props.Visible == nil or props.Visible
		})
	end

	return createElement("ImageLabel", v, {
		loader = loader,
		children = createElement(Fragment, {}, props.children or {})
	})
end

return ImageLabel