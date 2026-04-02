# test_4.jl - Tests the become! operation which swaps structural identities between objects.
include("Prototypes.jl")

function run_tests()
    println("Running tests for Phase 4: become! Operation...")

    # Create two different objects
    batman = object(name="Bruce Wayne", wealth=1000000000)
    superman = object(name="Clark Kent", power="Flight")

    # Original references (memory pointers)
    ref_batman = batman
    ref_superman = superman

    @assert batman.name == "Bruce Wayne"
    @assert superman.name == "Clark Kent"

    # Test become!
    become!(batman, superman)

    # The references to the memory blocks remain the same
    @assert ref_batman === batman
    @assert ref_superman === superman

    # But the contents of the objects are swapped!
    @assert batman.name == "Clark Kent"
    @assert superman.name == "Bruce Wayne"

    # Verify batman has Superman's slots
    @assert has_slot(batman, :wealth) == false
    @assert has_slot(batman, :power) == true

    # Verify superman has Batman's slots
    @assert has_slot(superman, :wealth) == true
    @assert has_slot(superman, :power) == false

    println("✓ become!() swaps identities while keeping references")

    println("All Phase 4 tests passed!")
end

run_tests()
