return function()
	local removeValue = require(script.Parent.removeValue)

	it("should remove the elements with the given value", function()
		local v = removeValue({ 1, 2, 3, 4, 5 }, 2)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(3)
		expect(v[3]).to.equal(4)
		expect(v[4]).to.equal(5)
		expect(v[5]).never.to.be.ok()
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3, 4, 5 }

		removeValue(v, 2)

		expect(v[2]).to.equal(2)
	end)
end