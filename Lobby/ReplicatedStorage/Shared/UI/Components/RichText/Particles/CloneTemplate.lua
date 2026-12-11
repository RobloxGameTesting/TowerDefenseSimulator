local CollectionService = game:GetService("CollectionService")

return function(instance, parent)
	local clone = instance:Clone()
	local children = clone:GetChildren()

	local attachmentReferenceWidth = instance:GetAttribute("AttachmentReferenceWidth")
	local enabledsByEffect = {}
	local cframesByAttachment = {}
	local sizeChangedConnection = nil

	for _, effect in clone:GetDescendants() do
		if effect:IsA("ParticleEmitter") or effect:IsA("Beam") then
			enabledsByEffect[effect] = effect.Enabled
		end
	end

	for _, attachment in children do
		if
			typeof(attachmentReferenceWidth) == "number"
			and attachmentReferenceWidth > 0
			and attachment:IsA("Attachment")
		then
			cframesByAttachment[attachment] = attachment.CFrame
		end

		CollectionService:AddTag(attachment, "RICHTEXT_PARTICLE")
		attachment.Parent = parent
	end

	clone:Destroy()

	if next(cframesByAttachment) then
		local function updateAttachmentPositions()
			local v = parent.Size.X / attachmentReferenceWidth

			for k, v2 in cframesByAttachment do
				k.CFrame = v2 + Vector3.new(v2.Position.X * (v - 1), 0, 0)
			end
		end

		updateAttachmentPositions()
		sizeChangedConnection = parent:GetPropertyChangedSignal("Size"):Connect(updateAttachmentPositions)
	end

	return children, enabledsByEffect, sizeChangedConnection
end