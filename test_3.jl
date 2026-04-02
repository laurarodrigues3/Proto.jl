# test_3.jl - Tests Multiple Inheritance, Parents Delegation Chain, and Parent Management.
include("Prototypes.jl")

function run_tests()
    println("Running tests for Phase 3: Parent Management...")

    # Create base objects for testing
    obj1 = object(name="Object 1", value=10)
    obj2 = object(name="Object 2", value=20)
    obj3 = object(name="Object 3", value=30)

    main_obj = object(name="Main Object")

    # 1. Test get_parents (initially delegates to the lobby)
    parents_inicial = get_parents(main_obj)
    @assert length(parents_inicial) == 1
    @assert parents_inicial[1] === lobby
    println("✓ get_parents() defaults to lobby")

    # 2. Test set_parents!
    set_parents!(main_obj, obj1, obj2)
    parents_after_set = get_parents(main_obj)
    @assert length(parents_after_set) == 2
    @assert parents_after_set[1] === obj1
    @assert parents_after_set[2] === obj2
    # Sweep delegations to confirm left-to-right priorities (obj1 has priority over obj2)
    @assert main_obj.value == 10
    println("✓ set_parents!() and left-to-right priority")

    # 3. Test add_parent!
    add_parent!(main_obj, obj3)
    parents_after_add = get_parents(main_obj)
    @assert length(parents_after_add) == 3
    @assert parents_after_add[end] === obj3
    println("✓ add_parent!()")

    # 4. Test remove_parent!
    remove_parent!(main_obj, obj1)
    parents_after_remove = get_parents(main_obj)
    @assert length(parents_after_remove) == 2
    @assert parents_after_remove[1] === obj2
    # Since obj1 was removed, the 'value' slot must now be found in obj2
    @assert main_obj.value == 20
    println("✓ remove_parent!() and fallback resolution")

    println("All Phase 3 tests passed!")
end

run_tests()
