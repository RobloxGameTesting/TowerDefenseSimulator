local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)

local createElement = React.createElement

return function(p)
	return createElement("Part", {
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		BottomSurface = Enum.SurfaceType.Smooth,
		TopSurface = Enum.SurfaceType.Smooth,
		CFrame = p.cframe,
		CastShadow = false,
		Color = Color3.fromRGB(136, 136, 136),
		EnableFluidForces = false,
		Material = Enum.Material.Glass,
		Size = Vector3.new(p.size, 0.001, p.size),
		Transparency = 1
	}, {
		mesh = createElement("SpecialMesh", {
			MeshType = Enum.MeshType.FileMesh,
			MeshId = "rbxassetid://3746001467",
			Scale = Vector3.new(p.size, 0.001, p.size)
		}),
		border = createElement("SurfaceGui", {
			AlwaysOnTop = true,
			PixelsPerStud = 32,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			Face = Enum.NormalId.Top,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		}, {
			border1 = createElement("ImageLabel", {
				Image = "rbxassetid://13022105306",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1)
			})
		}),
		boundary = createElement("SurfaceGui", {
			Brightness = 2,
			PixelsPerStud = 32,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			Face = Enum.NormalId.Top,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		}, {
			frame = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(2, 30)
			}),
			frame1 = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(30, 2)
			})
		}),
		highlight = createElement("Highlight", {
			DepthMode = Enum.HighlightDepthMode.Occluded,
			FillColor = Color3.fromRGB(255, 255, 255),
			FillTransparency = 0.8,
			OutlineTransparency = 1
		})
	})
end