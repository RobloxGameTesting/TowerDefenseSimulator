return function()
	local equalsDeep = require(script.Parent.equalsDeep)

	it("should return true if the arrays are equal", function()
		expect(equalsDeep({ 1, 2, 3 }, { 1, 2, 3 })).to.equal(true)
	end)

	it("should return false if the arrays are not equal", function()
		expect(equalsDeep({ 1, 2, 3 }, { 1, 2, 4 })).to.equal(false)
	end)

	it("should return true if nested arrays are equal", function()
		expect(equalsDeep({
			1,
			2,
			{ 3, 4 }
		}, {
			1,
			2,
			{ 3, 4 }
		})).to.equal(true)
	end)
end