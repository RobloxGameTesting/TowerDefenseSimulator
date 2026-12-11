return function()
	local Enum2 = require(script.Parent.Enum)

	it("Should throw when trying to index an invalid Enum", function()
		expect(function()
			local garbleGoop = Enum2.Team.GarbleGoop
			print(garbleGoop)
		end).to.throw()
	end)

	it("Should throw when trying to index an invalid set of Enums", function()
		expect(function()
			local garbleGoop = Enum2.GarbleGoop
			print(garbleGoop)
		end).to.throw()
	end)

	it("Should be able to access global enums properly", function()
		expect(function()
			local accessoryType = Enum2.AccessoryType
			local back = Enum2.AccessoryType.Back
			print(accessoryType, back)
		end).to.throw()
	end)
end