# test_5.jl
include("Prototypes.jl")

function run_tests()
    println("Running tests for Phase 5: Traits...")

    # 1. Test trait creation
    t1 = trait(a=1, b=2, method=(self) -> "I am Trait 1")
    @assert t1 isa Object
    @assert t1.a == 1
    @assert send(t1, :method) == "I am Trait 1"
    println("✓ trait() creation")

    # 2. Test use_trait!
    obj1 = object(a=100) # already has slot 'a'
    use_trait!(obj1, t1)
    @assert obj1.a == 100 # Not overwritten
    @assert obj1.b == 2   # Added from trait
    @assert send(obj1, :method) == "I am Trait 1" # Added from trait
    println("✓ use_trait!() handles existing slots")

    # 3. Test compose_traits (No Conflicts)
    t2 = trait(c=3, d=4)
    t_composed_no_conflict = compose_traits(t1, t2)
    @assert t_composed_no_conflict.a == 1
    @assert t_composed_no_conflict.c == 3
    println("✓ compose_traits() without conflicts")

    # 4. Test compose_traits (With Conflicts and ERROR)
    t3 = trait(b=99, e=5) # 'b' conflicts with t1 (value 2 vs 99)
    caught = false
    try
        compose_traits(t1, t3)
    catch e
        if isa(e, ErrorException) && e.msg == "Trait conflict on: b"
            caught = true
        else
            rethrow(e)
        end
    end
    @assert caught == true
    println("✓ compose_traits() correctly throws error on conflict")

    # 5. Test compose_traits (With Conflicts, but RESOLVED)
    resolved_trait = compose_traits(t1, t3; resolve=Dict(:b => 999))
    @assert resolved_trait.b == 999
    @assert resolved_trait.a == 1
    @assert resolved_trait.e == 5
    println("✓ compose_traits() with dictionary resolution")

    println("All Phase 5 tests passed!")
end

run_tests()
