local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local v = nil

local v2 = { "Boombox" }

local function getBlockoutPart()
	if v then
		return v
	end

	local blockoutPart = Instance.new("Part")
	blockoutPart.Name = "BlockoutPart"
	blockoutPart.Size = Vector3.new(1, 1, 1)
	blockoutPart.Anchored = true
	blockoutPart.CanCollide = false
	blockoutPart.CanQuery = true
	blockoutPart.CanTouch = false
	blockoutPart.Color = Color3.fromRGB(163, 162, 165)
	blockoutPart.Transparency = 0
	blockoutPart.Material = Enum.Material.SmoothPlastic

	for _, face in Enum.NormalId:GetEnumItems() do
		local texture = Instance.new("Texture")
		texture.Name = "Texture"
		texture.Color3 = Color3.new()
		texture.Face = face
		texture.StudsPerTileU = 0.5
		texture.StudsPerTileV = 0.5
		texture.Texture = "rbxassetid://6372755229"
		texture.Transparency = 0.8
		texture.Parent = blockoutPart
	end

	v = blockoutPart

	return blockoutPart
end

return {
	displayName = "Block Outs",
	description = "enemies are replaced with blockouts.",
	icon = 18488721960,
	onEnableClient = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, p2)
				if not p2 then
					return nil
				end

				if table.find(v2, p2.Name) then
					return p2
				end

				local model = p2.Model
				local blockOutParts = Instance.new("Folder")
				blockOutParts.Name = "BlockOutParts"

				for _, part in model:GetDescendants() do
					if not (part:IsA("BasePart") and part.Transparency ~= 1) then
						continue
					end

					part.Transparency = 1
					part.LocalTransparencyModifier = 0

					local rootPart = getBlockoutPart():Clone()
					rootPart.CFrame = part.CFrame
					rootPart.Size = part.Size
					rootPart.Anchored = false
					rootPart.Parent = blockOutParts
					rootPart.Name = "RootPart"

					local weldConstraint = Instance.new("WeldConstraint")
					weldConstraint.Part0 = rootPart
					weldConstraint.Part1 = part
					weldConstraint.Parent = rootPart
				end

				blockOutParts.Parent = model

				return p2
			end
		))
	end
}