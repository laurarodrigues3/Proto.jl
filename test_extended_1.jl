# test_extended.jl
include("PrototypesExtended.jl")

function run_tests()
    println("======================================================")
    println("Demonstration: Class System built through Prototypes")
    println("======================================================")

    # 1. Create a Base 'Animal' class
    Animal = @send Class subclass
    @send Animal :define_method Symbol("speak") [self | "I am an abstract animal!"]

    # Add a generic method that all animals inherit from the superclass
    @send Animal :define_method Symbol("eat") [self, food | "Mmm, eating " * food]

    # 2. Create a 'Dog' subclass
    Dog = @send Animal subclass
    # Override the :speak method
    @send Dog :define_method Symbol("speak") [self | "Woof! Woof!"]

    # 3. Create a 'Cat' subclass
    Cat = @send Animal subclass
    # Override the :speak method
    @send Cat :define_method Symbol("speak") [self | "Meow!"]

    # 4. Instantiate the classes (create objects from their factories)
    animal_instance = @send Animal new
    dog_instance = @send Dog new
    cat_instance = @send Cat new

    # 5. Test the behaviors
    @assert send(animal_instance, :speak) == "I am an abstract animal!"
    @assert send(dog_instance, :speak) == "Woof! Woof!"
    @assert send(cat_instance, :speak) == "Meow!"
    println("✓ Method instantiation and overriding")

    # Even though 'Dog' and 'Cat' override ':speak', they inherit ':eat' from the 'Animal' superclass via the instance_prototype chain
    @assert send(dog_instance, :eat, "a bone") == "Mmm, eating a bone"
    @assert send(cat_instance, :eat, "a fish") == "Mmm, eating a fish"
    println("✓ Superclass method inheritance")

    println("All Class Extension tests passed!\n\n\n")
end

function run_interactive_browser()
    println("======================================================")
    println("Interactive Session: Object Browser")
    println("======================================================")
    
    browser_test_animal = object(type="Animal Prototype", legs=4, breathe=(self) -> "Breathing...")
    browser_test_dog = clone(browser_test_animal, type="Dog Prototype", tail=true, bark=(self) -> "Woof!")
    browser_test_puppy = clone(browser_test_dog, type="Puppy Instance", name="Rex", age=1)

    println("Starting Object Browser with a test hierarchy...\n")
    browser(browser_test_puppy)
end

# Executar testes da lógica de classes
run_tests()

# Executar o browser interativo
run_interactive_browser()
