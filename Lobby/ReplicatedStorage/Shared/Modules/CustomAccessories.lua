local CustomAccessories = {}

function CustomAccessories.AddAccessories(parent, items)
	local scale = parent:GetScale()
	local attachmentsByName = {}
	local folders = {}

	for _, part in parent:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end

		for _, attachment in part:GetChildren() do
			if
				not attachment:IsA("Attachment")
				or attachmentsByName[attachment.Name]
				or not (attachment.Name ~= "RootRigAttachment" or attachment.Parent.Name ~= "LowerTorso")
			then
				continue
			end

			attachmentsByName[attachment.Name] = attachment
		end
	end

	parent:ScaleTo(1)

	for _, item in items do
		local clone = item:Clone()
		local model = Instance.new("Model")

		model.Name = item.Name
		model:AddTag("CustomAccessory")

		for _, child in pairs(clone:GetChildren()) do
			child.Parent = model
		end

		clone:Destroy()

		for _, descendant in model:GetDescendants() do
			if descendant:IsA("BasePart") then
				descendant.CanCollide = false
				descendant.CanTouch = false
				descendant.CanQuery = false
			elseif descendant:IsA("Attachment") then
				if descendant.Name ~= "Attachment" and descendant.Name:match("Attachment$") then
					local v = attachmentsByName[descendant.Name]

					if v then
						local accessoryWeld = Instance.new("Motor6D")
						accessoryWeld.Name = "AccessoryWeld"

						accessoryWeld.C0 = descendant.CFrame
						accessoryWeld.C1 = v.CFrame

						accessoryWeld.Part0 = descendant.Parent
						accessoryWeld.Part1 = v.Parent

						descendant.Parent.CFrame = v.Parent.CFrame * (accessoryWeld.C1 * accessoryWeld.C0:Inverse())

						accessoryWeld.Parent = descendant.Parent
					end
				end
			elseif descendant:IsA("Motor6D") and (descendant.Part0 == nil or descendant.Part1 == nil) then
				local part = parent:FindFirstChild(descendant.Name)

				if part and part:IsA("BasePart") then
					if descendant.Part0 == nil then
						descendant.Part0 = part
					elseif descendant.Part1 == nil then
						descendant.Part1 = part
					end
				end
			end
		end

		for _, jointInstance in pairs(model:GetDescendants()) do
			if not (jointInstance:IsA("JointInstance") and jointInstance.Part0 and jointInstance.Part1) then
				continue
			end

			if jointInstance.Part0 and jointInstance.Part0:IsDescendantOf(parent) then
				jointInstance.Part1.CFrame = jointInstance.Part0.CFrame * jointInstance.C0
			elseif jointInstance.Part1 and jointInstance.Part1:IsDescendantOf(parent) then
				jointInstance.Part0.CFrame = jointInstance.Part1.CFrame * jointInstance.C1
			end
		end

		table.insert(folders, model)
		model.Parent = parent
	end

	parent:ScaleTo(scale)

	return function()
		for _, v in folders do
			v:Destroy()
		end

		table.clear(folders)
	end
end

function CustomAccessories.RemoveAccessories(instance)
	for _, child in instance:GetChildren() do
		if child:HasTag("CustomAccessory") then
			child:Destroy()
		end
	end
end

return CustomAccessories