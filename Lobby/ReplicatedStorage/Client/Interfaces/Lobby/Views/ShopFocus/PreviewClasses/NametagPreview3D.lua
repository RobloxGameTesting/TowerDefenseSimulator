local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Modules = Shared.Modules
local Packages = ReplicatedStorage.Packages
local ui = Shared.UI

require(Modules.Animation)
local Maid = require(Modules.Maid)
local PreviewBase = require(script.Parent.PreviewBase)
local Promise = require(Packages.Promise)
local Sift = require(Packages.Sift)
local NewTags = require(Modules.Asset.Handlers.NewTags)

local RichText = require(ui.Components.RichText)

local function computeStudSize(vector2: Vector2) -- 1 equivalent call inferred from this helper
	local x = vector2.X
	local y = vector2.Y

	if x == 0 and y == 0 then
		return Vector3.new(10, 0.7, 0.4)
	end

	return (Vector3.new(x / 100, y / 100, 0.4))
end

local object = setmetatable({}, PreviewBase)
object.__index = object

function object.new(p)
	return (setmetatable(Sift.Dictionary.join(PreviewBase.new(p), {
		maid = Maid.new(),
		Spawn = object.Spawn
	}), object))
end

function object:Spawn(p: string, p2: string)
	return Promise.new(function(callback, callback2)
		local v = self:InitializeHumanoidModel():timeout(3):catch(warn)

		if not v then
			callback2("Failed to initialize humanoid model for NametagPreview3D")
			return
		end

		PreviewBase.TurnTowardsCamera(self)

		local newTags = NewTags(p2, false)
		local effect = newTags and newTags.Effect or p2
		local nametag = self:CreateNametag(p, string.lower(effect))
		nametag.Part.Parent = workspace
		nametag.Display.Parent = nametag.Part
		nametag.RichText.Parent = nametag.Display

		local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			nametag.RichText:Step(dt)
		end)

		self.maid:Mark(function()
			renderSteppedConnection:Disconnect()
			nametag.RichText:Destroy()
			nametag.Part:Destroy()
			nametag.Display:Destroy()
		end)

		callback(v)
	end)
end

function object.GetNametagWorldPosition(p)
	local head = p.model:FindFirstChild("Head")

	if head then
		return head.Position + Vector3.new(0, 1.5, 0)
	end

	return nil
end

function object:CreateNametag(p: string, p2: string)
	local part = Instance.new("Part")
	part.Anchored = true
	part.Transparency = 1
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Size = Vector3.new(10, 0.7, 0.4)

	local head = self.model:FindFirstChild("Head")
	local currentCamera = workspace.CurrentCamera

	if head then
		local v = head.Position + Vector3.new(0, 1.5, 0)
		part.CFrame = CFrame.new(v) * currentCamera.CFrame.Rotation
	else
		warn("Head not found in model, cannot position nametag")
	end

	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.CanvasSize = Vector2.new(300, 60)
	surfaceGui.PixelsPerStud = 100
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui.Face = Enum.NormalId.Back
	surfaceGui.Parent = part

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundTransparency = 1
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(1200, 60)
	frame.Parent = surfaceGui

	local function updateSize(p3, p4)
		part.Size = computeStudSize(Vector2.new(p3, p4)) -- inferred equivalent call
	end

	return {
		Part = part,
		Display = surfaceGui,
		RichText = RichText({
			textScale = 1,
			textSettings = { Font = "GothamBold" },
			text = string.format("<%s>%s</%s>", p2, p, p2),
			onSize = updateSize,
			adornee = part,
			Parent = frame
		})
	}
end

function object.Destroy(p)
	PreviewBase.Destroy(p)

	p.maid:Sweep()
end

return object