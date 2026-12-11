return function()
	local differenceSymmetric = require(script.Parent.differenceSymmetric)

	it("should return the symmetric difference between two arrays", function()
		local v = differenceSymmetric({ "hello", "world" }, { "cat", "dog", "hello" })

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)

		expect(table.find(v, "world")).to.be.ok()
		expect(table.find(v, "cat")).to.be.ok()
		expect(table.find(v, "dog")).to.be.ok()
	end)

	it("should accept vararg nil values", function()
		local v = differenceSymmetric({ "hello", "world" }, nil, { "cat", "dog", "hello" })

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)

		expect(table.find(v, "world")).to.be.ok()
		expect(table.find(v, "cat")).to.be.ok()
		expect(table.find(v, "dog")).to.be.ok()
	end)

	it("should accept multiple arrays", function()
		local v = differenceSymmetric({ "hello", "world" }, { "cat", "dog", "hello" }, { "hello", "panda" })

		expect(v).to.be.a("table")
		expect(#v).to.equal(4)

		expect(table.find(v, "world")).to.be.ok()
		expect(table.find(v, "cat")).to.be.ok()
		expect(table.find(v, "dog")).to.be.ok()
		expect(table.find(v, "panda")).to.be.ok()
	end)
end