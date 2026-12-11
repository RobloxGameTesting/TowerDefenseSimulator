return function()
	local equals = require(script.Parent.equals)

	it("should return true if the arrays are equal", function()
		expect(equals({ 1, 2, 3 }, { 1, 2, 3 })).to.equal(true)
	end)

	it("should return false if the arrays are not equal", function()
		expect(equals({ 1, 2, 3 }, { 1, 2, 4 })).to.equal(false)
	end)

	it("should return false for nested arrays", function()
		expect(equals({
			1,
			2,
			{ 3, 4 }
		}, {
			1,
			2,
			{ 3, 4 }
		})).to.equal(false)
	end)
end