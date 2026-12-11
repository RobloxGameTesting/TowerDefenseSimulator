return function()
	local difference = require(script.Parent.difference)

	it("should return the difference between two arrays", function()
		local v = difference({ "hello", "world" }, { "cat", "dog", "hello" })

		expect(v).to.be.a("table")
		expect(#v).to.equal(1)

		expect(table.find(v, "world")).to.be.ok()
	end)

	it("should accept vararg nil values", function()
		local v = difference({ "hello", "world" }, nil, { "cat", "dog", "hello" })

		expect(v).to.be.a("table")
		expect(#v).to.equal(1)

		expect(table.find(v, "world")).to.be.ok()
	end)

	it("should accept multiple arrays", function()
		local v = difference({ "hello", "world" }, { "cat", "dog", "hello" }, { "hello", "panda" })

		expect(v).to.be.a("table")
		expect(#v).to.equal(1)

		expect(table.find(v, "world")).to.be.ok()
	end)
end