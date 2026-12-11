return function()
	local removeIndex = require(script.Parent.removeIndex)

	it("should remove the element at the given index", function()
		local v = removeIndex({ 1, 2, 3 }, 2)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(3)
		expect(v[3]).never.to.be.ok()
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3 }

		removeIndex(v, 2)

		expect(v[2]).to.equal(2)
	end)

	it("should remove an element at the given negative index", function()
		local v = removeIndex({ 1, 2, 3 }, -1)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(3)
		expect(v[3]).never.to.be.ok()
	end)
end