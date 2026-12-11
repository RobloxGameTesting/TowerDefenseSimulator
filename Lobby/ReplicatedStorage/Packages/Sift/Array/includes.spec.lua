return function()
	local includes = require(script.Parent.includes)

	it("should return true if the given array includes the given value", function()
		local v = includes({ 1, 2, 3 }, 2)

		expect(v).to.equal(true)
	end)
end