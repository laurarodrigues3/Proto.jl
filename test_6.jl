# test_6.jl - Tests Control Structures, prototype booleans, ranges, numbers, and loops.
include("Prototypes.jl")

function run_tests()
    println("Running tests for Phase 6: Base Bridge and Flow Control...")

    # 1. Test Boolean Objects
    # true_obj
    @assert send(true, :ifTrue, () -> "true-block") == "true-block"
    @assert send(true, :ifFalse, () -> "false-block") === nothing
    @assert send(true, :not) === false_obj
    @assert send(true, :and, false) === false_obj
    @assert send(true, :or, false) === true_obj

    # false_obj
    @assert send(false, :ifTrue, () -> "true-block") === nothing
    @assert send(false, :ifFalse, () -> "false-block") == "false-block"
    @assert send(false, :not) === true_obj

    # ifTrueIfFalse
    @assert send(true, :ifTrueIfFalse, () -> "T", () -> "F") == "T"
    @assert send(false, :ifTrueIfFalse, () -> "T", () -> "F") == "F"
    println("✓ Boolean Objects (true_obj, false_obj, messages)")

    # 2. Test Blocks (Functions) and while Loops
    b_obj = to_object(() -> 5 + 5)
    @assert send(b_obj, :value) == 10

    let n = 1, total = 0
        send(() -> n <= 5, :whileTrue, () -> begin
            total += n
            n += 1
        end)
        @assert total == 15
    end

    let n = 1, total = 0
        send(() -> n > 5, :whileFalse, () -> begin
            total += n
            n += 1
        end)
        @assert total == 15
    end
    println("✓ Blocks and whileTrue / whileFalse Loops")

    # 3. Test Numbers
    r_obj = send(1, :to, 5)
    @assert r_obj == 1:5

    let vals = []
        send(4, :do, i -> push!(vals, i)) 
        @assert vals == [0, 1, 2, 3]
    end

    let count = 0
        send(3, :timesRepeat, () -> count += 1)
        @assert count == 3
    end
    println("✓ Numbers (:to, :do, :timesRepeat)")

    # 4. Test AbstractRange
    @assert send(1:5, :collect) == [1, 2, 3, 4, 5]
    
    res_sel = send(1:10, :select, x -> x % 2 == 0)
    @assert res_sel == [2, 4, 6, 8, 10]
    
    res_inj = send(1:5, :injectInto, 0, (acc, x) -> acc + x)
    @assert res_inj == 15
    
    res_by = send(send(1:10, :by, 3), :collect)
    @assert res_by == [1, 4, 7, 10]
    println("✓ Ranges (:do, :collect, :select, :injectInto, :by)")

    println("All Phase 6 tests passed!")
end

run_tests()
