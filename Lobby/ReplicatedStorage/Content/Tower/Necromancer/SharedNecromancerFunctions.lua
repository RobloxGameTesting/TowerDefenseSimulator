local v = {
	["Creepy Santa"] = { "Root", "Torso", "LeftArm", "Start" },
	Lunar = { "Root", "Torso", "L_Arm", "L_Handle", "Start" }
}
local SharedNecromancerFunctions = {}

function SharedNecromancerFunctions.isConfigured(instance): boolean
	return instance:FindFirstChild("ProjectileStart") ~= nil or v[instance.Name] ~= nil
end

function SharedNecromancerFunctions.getStart(instance)
	local projectileStart = instance:FindFirstChild("ProjectileStart")

	if projectileStart then
		assert(projectileStart:IsA("ObjectValue"), "Necromancer ProjectileStart must be an ObjectValue")
		local value = projectileStart.Value
		assert(
			value and value:IsA("Attachment") and value:IsDescendantOf(instance),
			"Necromancer ProjectileStart must reference an attachment inside its model"
		)

		return value
	else
		local v2 = v[instance.Name]

		if not v2 then
			return nil
		end

		local attachment = instance:FindFirstChild("BoneVFX") or instance.PrimaryPart

		for _, childName in v2 do
			attachment = attachment and attachment:FindFirstChild(childName)
		end

		if not attachment then
			return nil
		end

		assert(attachment:IsA("Attachment"), "Necromancer rig start must be an Attachment")
		return attachment
	end
end

return SharedNecromancerFunctions