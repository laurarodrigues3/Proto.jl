# test_7.jl - Tests syntactic sugar including block literals and the @send macro.
include("Prototypes.jl")

function run_tests()
    println("Running tests for Phase 7: The @send Macro...")

    dog = object(
        name="Rex",
        speak=(self) -> "$(self.name) says: Woof!",
        rename=(self, new_name) -> (self.name = new_name; self)
    )

    # 1. Unary and Keyword Messages
    @assert @send(dog, name) == "Rex"
    @assert @send(dog, speak) == "Rex says: Woof!"
    
    @send dog :rename "Max"
    @assert @send(dog, name) == "Max"
    println("✓ Unary and Keyword Messages")

    # 2. Multi-keyword Concatenation
    @assert (@send true_obj :ifTrue ["positive"] :ifFalse ["negative"]) == "positive"
    @assert (@send false_obj :ifTrue ["positive"] :ifFalse ["negative"]) == "negative"
    println("✓ Multi-keyword Concatenation")

    # 3. Block Literals (Square Bracket Syntax)
    @assert (@send [2 + 3] value) == 5
    @assert (@send [x | x * 2] :value 5) == 10
    @assert (@send [x, y | (x + y)] :value 3 4) == 7

    let vals = Int[]
        @send 5 :do [i | push!(vals, i)]
        @assert vals == [0, 1, 2, 3, 4]
    end

    let n = 1, total = 0
        @send [n <= 5] :whileTrue [total += n; n += 1]
        @assert total == 15
    end

    let count = 0
        @send 3 :timesRepeat [count += 1]
        @assert count == 3
    end
    println("✓ Block Literals")

    # 4. Complex Examples
    res_inject = @send @send(1, :to, 5) :inject 0 :into [acc, x | (acc + x)]
    @assert res_inject == 15
    println("✓ Complex Examples")

    println("All Phase 7 tests passed!")
end

run_tests()
