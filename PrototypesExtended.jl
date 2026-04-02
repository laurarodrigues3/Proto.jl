# PrototypesExtended.jl
include("Prototypes.jl")

# Extension 1: Class System - Extends the prototype model to support class-based instantiation.

# The global base prototype Class
const Class = object()

# The :instance_prototype acts as the blueprint that will store the class methods
set_slot!(Class, :instance_prototype, object())

# :subclass creates a new class that inherits from the current one
set_slot!(Class, :subclass, (self) -> begin
    new_class = clone(self)
    set_slot!(new_class, :instance_prototype, clone(self.instance_prototype))
    return new_class
end)

# :new instantiates the class from its blueprint
set_slot!(Class, :new, (self) -> begin
    return clone(self.instance_prototype)
end)

# :define_method adds new methods to the class blueprint
set_slot!(Class, :define_method, (self, name::Symbol, func::Function) -> begin
    set_slot!(self.instance_prototype, name, func)
    return self
end)

# Extension 2: Object Browser - Interactive text-based REPL tool for traversing delegation chains.

function browser(obj::Object)
    current_obj = obj
    while true
        println("╔════════════════════════════════════════╗")
        println("║              OBJECT BROWSER            ║")
        println("╚════════════════════════════════════════╝")
        println("Navigate through the prototype system hierarchy.")
        println("Enter the parent number to go up the chain.")
        println("Enter 0 to close the tool.")
        println("-----------------------------------------")
        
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
        
        slots = own_slots(current_obj)
        if isempty(slots)
            println(" Local Slots: (None)")
        else
            println(" Local Slots:")
            println("  NAME           | VALUE")
            println("  ---------------|-----------------------")
            for name in slots
                val = get_slot(current_obj, name)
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
