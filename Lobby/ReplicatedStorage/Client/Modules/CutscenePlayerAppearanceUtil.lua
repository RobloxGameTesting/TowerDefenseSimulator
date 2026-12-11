local CutscenePlayerAppearanceUtil = {}

local frozen = table.freeze({
	"HumanoidRootPart",
	"Head",
	"UpperTorso",
	"LowerTorso",
	"LeftUpperArm",
	"LeftLowerArm",
	"LeftHand",
	"RightUpperArm",
	"RightLowerArm",
	"RightHand",
	"LeftUpperLeg",
	"LeftLowerLeg",
	"LeftFoot",
	"RightUpperLeg",
	"RightLowerLeg",
	"RightFoot"
})

local frozen2 = table.freeze({
	BodyDepthScale = 1,
	BodyHeightScale = 0.95,
	BodyProportionScale = 1,
	BodyTypeScale = 0.3,
	BodyWidthScale = 1,
	HeadScale = 1
})

local function clearTags(instance) -- 2 equivalent calls inferred from this helper
	for _, tag in instance:GetTags() do
		instance:RemoveTag(tag)
	end
end

function CutscenePlayerAppearanceUtil.PrepareModel(folder)
	clearTags(folder) -- inferred equivalent call

	for _, child in folder:GetChildren() do
		if
			child:IsA("Accessory")
			or child:IsA("BodyColors")
			or child:IsA("Humanoid")
			or child:IsA("Pants")
			or (child:IsA("Shirt") or child:IsA("ShirtGraphic"))
		then
			continue
		end

		if not (not child:IsA("BasePart") or table.find(frozen, child.Name) == nil) then
			continue
		end

		child:Destroy()
	end

	for _, descendant in folder:GetDescendants() do
		clearTags(descendant) -- inferred equivalent call

		if descendant:IsA("Animator") or descendant:IsA("LuaSourceContainer") or descendant:IsA("Motor6D") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = false
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.Massless = true
			descendant.LocalTransparencyModifier = 0
		end
	end

	local humanoid = folder:FindFirstChildOfClass("Humanoid")

	if not humanoid then
		return
	end

	for childName, v in frozen2 do
		local numberValue = humanoid:FindFirstChild(childName)

		if numberValue and numberValue:IsA("NumberValue") then
			numberValue.Value = v
		end
	end

	humanoid.AutoRotate = false
	humanoid.EvaluateStateMachine = false
end

function CutscenePlayerAppearanceUtil.ClonePlayer(player)
	local character = player.Character

	if not character then
		return nil, "Player has no character"
	end

	local archivable = character.Archivable
	character.Archivable = true

	local success, result = pcall(function()
		return character:Clone()
	end)

	character.Archivable = archivable

	if not success then
		return nil, (tostring(result))
	end

	if typeof(result) == "Instance" and result:IsA("Model") then
		local humanoid = result:FindFirstChildOfClass("Humanoid")

		if humanoid and humanoid.RigType == Enum.HumanoidRigType.R15 then
			CutscenePlayerAppearanceUtil.PrepareModel(result)

			return result, nil
		end

		result:Destroy()
		return nil, "Character is not R15"
	end

	if typeof(result) == "Instance" then
		result:Destroy()
	end

	return nil, "Character clone was not a Model"
end

function CutscenePlayerAppearanceUtil.BindToRig(parent, instance)
	for _, childName in frozen do
		local part = parent:FindFirstChild(childName)
		local part2 = instance:FindFirstChild(childName)

		if part and part:IsA("BasePart") then
			if not (part2 and part2:IsA("BasePart")) then
				return nil, nil, `Appearance is missing {childName}`
			end
		else
			return nil, nil, `Authored rig is missing {childName}`
		end
	end

	for _, childName in frozen do
		local child = parent:FindFirstChild(childName)
		local child2 = instance:FindFirstChild(childName)

		if childName == "Head" then
			for _, v in child:QueryDescendants("Decal") do
				if v.Name == "face" then
					v:Destroy()
				end
			end
		end

		child2.CFrame = child.CFrame
		child.Transparency = 1

		local cutsceneAppearanceWeld = Instance.new("WeldConstraint")
		cutsceneAppearanceWeld.Name = "CutsceneAppearanceWeld"
		cutsceneAppearanceWeld.Part0 = child
		cutsceneAppearanceWeld.Part1 = child2
		cutsceneAppearanceWeld.Parent = child2
	end

	local count = 0

	for _, accessory in instance:GetChildren() do
		if not accessory:IsA("Accessory") then
			continue
		end

		local handle = accessory:FindFirstChild("Handle")

		if not (handle and handle:IsA("BasePart")) then
			continue
		end

		local accessoryWeld = handle:FindFirstChild("AccessoryWeld")

		local v = accessoryWeld and accessoryWeld:IsA("Weld")

		if v then
			if accessoryWeld.Part0 == handle then
				v = accessoryWeld.Part1

				if v then
					if accessoryWeld.Part1.Parent == instance then
						v = table.find(frozen, accessoryWeld.Part1.Name) ~= nil
					else
						v = false
					end
				end
			else
				v = false
			end
		end

		if v then
			count += 1
		end
	end

	instance.Name = `{parent.Name}_Appearance`
	instance.Parent = parent

	return #frozen, count, nil
end

return CutscenePlayerAppearanceUtil