# test_1.jl - Tests basic Object creation, cloning, and fundamental slot management API.
include("Prototypes.jl")

function run_tests()
    println("Running tests for Phase 1...")
    
    # 1. Test basic object creation and slot access
    point = object(x=1, y=2)
    @assert get_slot(point, :x) == 1
    @assert get_slot(point, :y) == 2
    println("✓ Basic object creation and slot access")

    # 2. Test cloning and delegation
    point3d = clone(point, z=0)
    @assert get_slot(point3d, :x) == 1
    @assert get_slot(point3d, :y) == 2
    @assert get_slot(point3d, :z) == 0
    println("✓ Cloning and delegation")

    # 3. Test has_slot
    @assert has_slot(point3d, :x) == true
    @assert has_slot(point3d, :z) == true
    @assert has_slot(point3d, :w) == false
    println("✓ has_slot")

    # 4. Test own_slots
    @assert :z in own_slots(point3d)
    @assert !(:x in own_slots(point3d))
    println("✓ own_slots")

    # 5. Test set_slot!
    set_slot!(point3d, :x, 10)
    @assert get_slot(point3d, :x) == 10
    @assert get_slot(point, :x) == 1 
    println("✓ set_slot! override")

    println("All tests passed!")
end

run_tests()
