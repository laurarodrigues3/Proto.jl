# test_2.jl - Tests Property Overloading (dot syntax) and Message Passing via send().
include("Prototypes.jl")

function run_tests()
    println("Running tests for Phase 2...")

    # 1. Test Property Syntax (obj.x)
    point = object(x=1, y=2)
    @assert point.x == 1
    point.x = 10
    @assert point.x == 10
    println("✓ Property Syntax")

    # 2. Test Message Passing (send without extra arguments)
    dog = object(
        name="Rex",
        speak=(self) -> "$(self.name) says: Woof!"
    )
    @assert send(dog, :speak) == "Rex says: Woof!"
    @assert send(dog, :name) == "Rex"
    println("✓ Basic Send")

    # 3. Test Send with additional arguments
    calculator = object(
        value=0,
        add=(self, n) -> (self.value += n; self),
        sub=(self, n) -> (self.value -= n; self)
    )
    send(calculator, :add, 10)
    send(calculator, :sub, 3)
    @assert calculator.value == 7
    println("✓ Send with Arguments")

    # 4. Test Lobby Defaults (isA, respondsTo, clone)
    animal = object(legs=4)
    dog2 = clone(animal, name="Boby", speak=(self) -> "$(self.name) says: Woof!")
    boby_clone = send(dog2, :clone)

    @assert send(boby_clone, :isA, dog2) == true
    @assert send(boby_clone, :isA, animal) == true
    @assert send(boby_clone, :isA, object()) == false

    @assert send(boby_clone, :respondsTo, :speak) == true
    @assert send(boby_clone, :respondsTo, :fly) == false
    println("✓ Lobby Defaults (isA, respondsTo, clone)")

    # 5. Test doesNotUnderstand
    caught = false
    try
        send(dog, :fly) 
    catch e
        if isa(e, ErrorException) && e.msg == "Object does not understand message :fly"
            caught = true
        else
            rethrow(e)
        end
    end
    @assert caught == true
    println("✓ doesNotUnderstand correctly throws error")

    println("All Phase 2 tests passed!")
end

run_tests()