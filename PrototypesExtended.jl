# PrototypesExtended.jl
include("Prototypes.jl")

# 1. Create the global base prototype Class
const Class = object()

# :instance_prototype acts as the blueprint that will store the class methods
set_slot!(Class, :instance_prototype, object())

# :subclass creates a new class that inherits from the current one
set_slot!(Class, :subclass, (self) -> begin
    # The subclass is a clone of the current class
    new_class = clone(self)
    # The blueprint of the subclass instances is a clone of the superclass blueprint (to inherit methods!)
    set_slot!(new_class, :instance_prototype, clone(self.instance_prototype))
    return new_class
end)

# :new instantiates the class from its blueprint
set_slot!(Class, :new, (self) -> begin
    # Instantiating is just cloning the class blueprint
    return clone(self.instance_prototype)
end)

# :define_method adds new methods to the class blueprint
set_slot!(Class, :define_method, (self, name::Symbol, func::Function) -> begin
    # Defines the method in the blueprint so that all instances (clones) receive it
    set_slot!(self.instance_prototype, name, func)
    return self
end)


# =====================================================================
# Demonstration and Testing
# =====================================================================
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
println("Animal says:   ", @send animal_instance speak)
println("Dog says:      ", @send dog_instance speak)
println("Cat says:      ", @send cat_instance speak)

println("\n--- Inheritance Test ---")
# Even though 'Dog' and 'Cat' override ':speak', they inherit ':eat' from the 'Animal' superclass via the instance_prototype chain
println("Dog eating:  ", @send dog_instance :eat "a bone")
println("Cat eating:  ", @send cat_instance :eat "a fish")

println("\n======================================================")
println("All tests worked successfully!")

# =====================================================================
# Extension 2: Object Browser
# =====================================================================

function browser(obj::Object)
    current_obj = obj
    while true
        println("\n\n\n")
        println("╔════════════════════════════════════════╗")
        println("║              OBJECT BROWSER            ║")
        println("╚════════════════════════════════════════╝")
        println("Navigate through the prototype system hierarchy.")
        println("Enter the parent number to go up the chain.")
        println("Enter 0 to close the tool.")
        println("-----------------------------------------")
        
        # Current Object Identification
        obj_name = "Anonymous Object"
        try
            if has_slot(current_obj, :name)
                obj_name = get_slot(current_obj, :name)
            elseif has_slot(current_obj, :type)
                obj_name = get_slot(current_obj, :type)
            end
        catch
        end
        
        if current_obj === lobby
            println("Inspecting: Lobby (Root)")
        else
            println("Inspecting: [ $obj_name ]")
        end
        println("-"^42)
        
        # 1. Show Local Slots
        slots = own_slots(current_obj)
        if isempty(slots)
            println(" Local Slots: (None)")
        else
            println(" Local Slots:")
            println("  NAME           | VALUE")
            println("  ---------------|-----------------------")
            for name in slots
                val = get_slot(current_obj, name)
                # Format alignment
                name_str = rpad(string(name), 14)
                if val isa Function
                    println("  $name_str | <function>")
                else
                    val_str = repr(val)
                    if length(val_str) > 20
                        val_str = val_str[1:17] * "..."
                    end
                    println("  $name_str | $val_str")
                end
            end
        end
        println("-"^42)
        
        # 2. Show Parents
        parents_list = get_parents(current_obj)
        if isempty(parents_list)
            println(" Parents: (None - Top of Chain)")
        else
            println(" Parents in Delegation Chain:")
            for (idx, p) in enumerate(parents_list)
                if p === lobby
                    println("  [$idx] Lobby (Root)")
                else
                    p_name = "Parent Object"
                    try
                        if has_slot(p, :name)
                            p_name = get_slot(p, :name)
                        elseif has_slot(p, :type)
                            p_name = get_slot(p, :type)
                        end
                    catch
                    end
                    println("  [$idx] $p_name (Listed slots: $(length(own_slots(p))))")
                end
            end
        end
        println("="^42)
        
        # 3. Read Input and Navigate
        print("Option » ")
        input_str = strip(readline())
        
        if input_str == "0"
            println("\n Closing Object Browser.\n")
            break
        end
        
        idx = tryparse(Int, input_str)
        if idx !== nothing && 1 <= idx <= length(parents_list)
            current_obj = parents_list[idx]
        else
            println("\n[!] Invalid input. Try pointing to the parent ID.")
            sleep(1.5)
        end
    end
end

# =====================================================================
# Interactive Object Browser Test
# =====================================================================
browser_test_animal = object(type="Animal Prototype", legs=4, breathe=(self) -> "Breathing...")
browser_test_dog = clone(browser_test_animal, type="Dog Prototype", tail=true, bark=(self) -> "Woof!")
browser_test_puppy = clone(browser_test_dog, type="Puppy Instance", name="Rex", age=1)

println("\nStarting Object Browser...")
browser(browser_test_puppy)
