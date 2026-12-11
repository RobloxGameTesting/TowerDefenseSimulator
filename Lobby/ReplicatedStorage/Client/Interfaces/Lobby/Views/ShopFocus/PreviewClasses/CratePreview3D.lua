local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages

local NewCrates = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewCrates)
local PreviewBase = require(script.Parent.PreviewBase)
local Promise = require(Packages.Promise)
local Sift = require(Packages.Sift)

local object = setmetatable({}, PreviewBase)
object.__index = object

local function setModelAnchored(folder, anchored: boolean)
	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = anchored
		end
	end
end

local function getPrimaryPart(model) -- 1 equivalent call inferred from this helper
	if model.PrimaryPart then
		return model.PrimaryPart
	end

	local basePart = model:FindFirstChildWhichIsA("BasePart", true)

	if basePart then
		model.PrimaryPart = basePart
	end

	return basePart
end

function object.new(crateName: string)
	local newCrates = NewCrates(crateName)
	assert(newCrates and newCrates.Model, `Crate model not found for "{crateName}"`)

	local clone = newCrates.Model:Clone()
	clone.Name = `{crateName} Crate Preview`

	return (setmetatable(
		Sift.Dictionary.join(PreviewBase.new(clone), {
			crateName = crateName,
			Spawn = object.Spawn,
			Destroy = object.Destroy
		}),
		object
	))
end

function object.Spawn(p)
	return Promise.new(function(callback, callback2)
		local lobby = workspace:FindFirstChild("Lobby")
		local shopFocus = lobby and lobby:FindFirstChild("ShopFocus")

		if not shopFocus then
			callback2("'ShopFocus' not found in workspace.Lobby for ShopFocus")
			return
		end

		local main = shopFocus:FindFirstChild("Main")

		if not main then
			callback2("Spawn part not found in 'ShopFocus' for ShopFocus")
			return
		end

		local model = p.model
		local primaryPart = getPrimaryPart(model) -- inferred equivalent call

		if not primaryPart then
			callback2("Model has no BasePart for ShopFocus")
			return
		end

		setModelAnchored(model, true)
		model:ScaleTo(1.3)

		local v = main.Position.Y + main.Size.Y / 2
		local v2 = Vector3.new(main.Position.X, v + primaryPart.Size.Y / 2, main.Position.Z) - primaryPart.Position

		model:PivotTo(model:GetPivot() + v2)
		model.Parent = workspace

		PreviewBase.TurnTowardsCamera(p)

		callback(model)
	end)
end

function object.Destroy(p)
	PreviewBase.Destroy(p)
end

return object