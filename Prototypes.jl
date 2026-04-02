# Prototypes.jl 

################## Phase 1 ##################


# Defines the Object concept
mutable struct Object
    slots::Dict{Symbol,Any}
    parents::Vector{Object}

    # Internal constructor for an empty object
    function Object()
        new(Dict{Symbol,Any}(), Object[])
    end

    # Internal constructor with slots and parents
    function Object(slots::Dict{Symbol,Any}, parents::Vector{Object})
        new(slots, parents)
    end
end

# The root object of the system
const lobby = Object()

# Checks if the object has the slot defined directly
function has_own_slot(obj::Object, name::Symbol)
    return haskey(obj.slots, name)
end

# Returns the list of slots defined in the object
function own_slots(obj::Object)
    return collect(keys(obj.slots))
end

# Adds or modifies a slot locally
function set_slot!(obj::Object, name::Symbol, value::Any)
    obj.slots[name] = value
    return value
end

# Creates a new object that delegates to the lobby with the fields and values passed in "otherfields"
function object(; otherfields...) # otherfields will be an iterable of fields and values passed in the function arguments (... - accepts any number of arguments)
    # 1. New object delegating to the lobby
    obj = Object(Dict{Symbol,Any}(), [lobby]) # creates an object with empty slots and delegating to the lobby

    # 2. Fill the local slots from otherfields
    for (key, value) in otherfields
        set_slot!(obj, key, value) # adds the fields and values to the object
    end

    return obj
end

# Creates a new object that delegates to the original prototype
function clone(original::Object; otherfields...)
    clone = Object(Dict{Symbol,Any}(), [original]) # creates an object with empty slots and delegating to the original

    for (key, value) in otherfields
        set_slot!(clone, key, value) # adds the fields and values to the object
    end

    return clone
end

# Checks for the existence of the slot in the object itself or in its parents (depth-first search, left to right)
function has_slot(obj::Object, name::Symbol)
    # 1. Local check
    if has_own_slot(obj, name)
        return true
    end

    # 2. Search in parents, because it was not found in the object itself
    for parent in obj.parents
        if has_slot(parent, name) # if found in parent, returns true
            return true
        end
    end

    return false
end

# Gets the slot value from the object itself or from its parents
function get_slot(obj::Object, name::Symbol)
    # 1. Local check
    if has_own_slot(obj, name)
        return obj.slots[name]
    end

    # 2. Delegate to parents
    for parent in obj.parents
        if has_slot(parent, name)
            # We use has_slot to check before get_slot to follow the same search order (DFS)
            # although it might be a bit inefficient, it's safer for now.
            # actually, to be totally correct, we should return the value of the first parent that has it.
            return get_slot(parent, name)
        end
    end

    # Not found
    error("Slot not found: $name")
end

################## Phase 2 ##################

# 1. Property Overloading (Override of Julia's original getproperty and setproperty! functions)
function Base.getproperty(obj::Object, sym::Symbol)
    # Determines if it returns a dictionary (slots)/list (parents) or if it returns a variable (e.g. point.x)
    if sym === :slots || sym === :parents
        # if you used obj.slots in here, Julia would call getproperty again, and the program would crash with a stack overflow (infinite loop)
        # Returns the dictionary or the list
        return getfield(obj, sym)
    else
        # returns the slot value, or else calls doesNotUnderstand
        return get_slot(obj, sym)
    end
end

function Base.setproperty!(obj::Object, sym::Symbol, value)
    if sym === :slots || sym === :parents
        return setfield!(obj, sym, value)
    else
        return set_slot!(obj, sym, value)
    end
end

# 2. send Function
function send(raw_obj::Any, msg::Symbol, args...)
    obj = to_object(raw_obj)
    if has_slot(obj, msg)
        val = get_slot(obj, msg)
        if isa(val, Function) # Checks variable type
            return val(obj, args...) # Executes the function and passes the object as self
        else
            return val # If not a function, returns the value
        end
    else
        return send(obj, :doesNotUnderstand, msg, args...) # If it doesn't have the slot, calls doesNotUnderstand
    end
end

# Recursively checks if the 'original' object is in the hierarchy (delegation chain) of 'obj'.
# Practical Example (Boby's Case):
# 1. Animal  (base prototype) 
# 2. Dog     (parent: Animal)
# 3. Boby    (parent: Dog)
# 
# If we call is_in_delegation_chain(Boby, Animal):
# - Is Boby an Animal? No. -> Searches in parents (Dog).
# - Is Dog an Animal? No.  -> Searches in Dog's parents (Animal).
# - Is Animal an Animal? Yes! -> Returns true.
function is_in_delegation_chain(obj::Object, original::Object)
    if obj === original
        return true
    end
    for p in obj.parents
        if is_in_delegation_chain(p, original)
            return true
        end
    end
    return false
end

# 3. Lobby population, so that all objects inherit lobby methods, received args + function to execute
lobby.doesNotUnderstand = (self, msg, args...) -> error("Object does not understand message :$msg")
lobby.clone = (self) -> clone(self)
lobby.isA = (self, proto) -> is_in_delegation_chain(self, proto)
lobby.respondsTo = (self, msg) -> has_slot(self, msg)

################## Phase 3 ##################

# Returns the current vector of parents of the object (obj.parents)
function get_parents(obj::Object)
    return obj.parents
end

# Adds the parent to the end of obj's vector of parents
# The delegation order is resolved from left to right, giving lowest priority to the new parent
# Returns the updated object itself
function add_parent!(obj::Object, parent::Object)
    push!(obj.parents, parent)
    return obj
end

# Removes the exact reference of the parent from obj's vector of parents
# Comparison is done by identity (!==)
# Returns the updated object itself
function remove_parent!(obj::Object, parent::Object)
    filter!(p -> p !== parent, obj.parents) # filter removes elements from a vector that do not satisfy a condition
    return obj
end

# completely replaces the obj's list of parents with the passed objects
function set_parents!(obj::Object, parents::Object...)
    empty!(obj.parents)
    append!(obj.parents, parents)
    return obj
end

################## Phase 4 ##################

# Swaps the internal identity of two objects (slots and parents)
# The references (original pointers) remain the same.
# Returns the modified object 'a'.
function become!(a::Object, b::Object)
    # 1. Swap slot references
    temp_slots = a.slots
    a.slots = b.slots
    b.slots = temp_slots

    # 2. Swap parent references
    temp_parents = a.parents
    a.parents = b.parents
    b.parents = temp_parents

    return a
end

################## Phase 5 ##################

# A trait is just a normal object with methods in its slots
function trait(; methods...)
    return object(; methods...)
end

# Adds the trait's methods to the object which it previously didn't have. Does not replace existing slots
function use_trait!(obj::Object, trait::Object)
    for (name, value) in trait.slots
        if !has_own_slot(obj, name)
            set_slot!(obj, name, value)
        end
    end
    return obj
end

# Joins several traits into one new trait
# Detects conflicts if two traits define the same slot and resolves them using the resolve dictionary
function compose_traits(traits::Object...; resolve=Dict())
    seen_slots = Dict{Symbol, Any}()
    conflicts = Set{Symbol}()

    # Identify all slots and mark conflicts
    for t in traits
        for (name, value) in t.slots
            if haskey(seen_slots, name)
                if seen_slots[name] !== value # If the values/functions are different, there's a conflict
                    push!(conflicts, name)
                end
            else
                seen_slots[name] = value
            end
        end
    end

    # Create a new trait
    new_trait = trait()

    # Fill the slots of the new trait and apply resolutions where necessary
    for (name, value) in seen_slots
        if name in conflicts
            if haskey(resolve, name) # If there's a user-provided resolution for the conflict
                set_slot!(new_trait, name, resolve[name])
            else
                error("Trait conflict on: $name")
            end
        else
            set_slot!(new_trait, name, value)
        end
    end

    return new_trait
end

################## Phase 6 ##################

# boolean prototype true (executes the block if true based on message passing)
const true_obj = object(
    ifTrue = (self, block) -> send(block, :value),
    ifFalse = (self, block) -> nothing,
    ifTrueIfFalse = (self, t_block, f_block) -> send(t_block, :value),
    not = (self) -> false_obj,
    # standard logic of AND and OR is being applied (false - 0, true - 1)
    and = (self, other) -> to_object(other),
    or = (self, other) -> self
)

# boolean prototype false (executes the block if false based on message passing)
const false_obj = object(
    ifTrue = (self, block) -> nothing,
    ifFalse = (self, block) -> send(block, :value),
    ifTrueIfFalse = (self, t_block, f_block) -> send(f_block, :value),
    not = (self) -> true_obj,
    # standard logic of AND and OR is being applied (false - 0, true - 1)
    and = (self, other) -> self, #
    or = (self, other) -> to_object(other),
)

function to_object(x::Object)
    return x
end

function to_object(x::Bool)
    if x
        return true_obj
    else
        return false_obj
    end
end

# block loops (whileTrue / whileFalse)
function to_object(f::Function)
    return object(
        value = (self, args...) -> f(args...), # executes the function
        
        whileTrue = (self, body_block) -> begin # executes the block if true
            # Evaluates the condition and sends the :ifTrue message
            send(send(self, :value), :ifTrue, () -> begin 
                # If true, executes the body
                send(body_block, :value)
                # And recursively calls (the loop itself!)
                send(self, :whileTrue, body_block)
            end)
        end,

        whileFalse = (self, body_block) -> begin # executes the block if false
            # Evaluates the condition and sends the :ifFalse message
            send(send(self, :value), :ifFalse, () -> begin
                # If false, executes the body
                send(body_block, :value)
                # And recursively calls
                send(self, :whileFalse, body_block)
            end)
        end
    )
end


function to_object(r::AbstractRange)
    return object(
        # iterates over the range elements
        var"do" = (self, block) -> begin
            let current = first(r), fim = last(r), s = step(r)
                # Selects the comparator via prototype system message (no Julia ternary)
                cmp = send(s > 0, :ifTrueIfFalse, () -> (<=), () -> (>=))
                send(() -> cmp(current, fim), :whileTrue, () -> begin
                    send(block, :value, current)
                    current += s
                end)
            end
        end,
        # transforms the range into a list
        collect = (self) -> begin
            res = []
            send(self, :do, x -> push!(res, x))
            return res
        end,
        # filters the range elements based on a predicate 
        select = (self, pred) -> begin
            res = []
            # the do is made to iterate over the range elements
            send(self, :do, x -> send(send(pred, :value, x), :ifTrue, () -> push!(res, x))) #if a range element satisfies the predicate, add it to the list
            # returns filtered list
            return res
        end,
        
        # used to reduce the range to a single value (using a binary operator)
        injectInto = (self, initial, bin_op) -> begin
            acc = initial
            send(self, :do, x -> acc = send(bin_op, :value, acc, x))
            return acc
        end,
        # a new range is created with a different step (e.g. 1:10 -> 1:2:10)
        by = (self, step_val) -> first(r):step_val:last(r)
    )
end

function to_object(n::Number)
    return object(
        # creates a range from n to stop (e.g. n=1, stop=10 -> 1:10)
        to = (self, stop) -> n:stop,
        
        # Iterator from 0 to n-1 (uses 'to' to create the range and 'do' to iterate over it)
        var"do" = (self, block) -> send(send(0, :to, n - 1), :do, block),
        
        # Repeats a block (a function/method) n times
        timesRepeat = (self, block) -> send(send(1, :to, n), :do, i -> send(block, :value))
    )
end

################## Phase 7 ##################

# Helper Function for Block Transformation 
function translate_blocks(ex)
    if !(ex isa Expr)
        return ex
    end
    # Checks if it's a block literal (syntax [ ... ])
    if ex.head == :vect || ex.head == :vcat || ex.head == :hcat
        if isempty(ex.args)
            # If empty, return an empty block
            return Expr(:->, Expr(:tuple), Expr(:block))
        end

        last_arg = ex.args[end]
        
        # The parser groups the | with its two immediate delimiters
        if last_arg isa Expr && last_arg.head == :call && last_arg.args[1] == :|
            params = ex.args[1:end-1]
            push!(params, last_arg.args[2]) # Extracts the last parameter bound to `|`
            
            # The body is everything that comes after the '|'
            body = last_arg.args[3]
            body = body isa Expr && body.head == :block ? body : Expr(:block, body)
            
            return Expr(:->, Expr(:tuple, params...), translate_blocks(body))
        else
            # Block without parameters
            body = length(ex.args) == 1 ? ex.args[1] : Expr(:block, ex.args...)
            return Expr(:->, Expr(:tuple), translate_blocks(body))
        end
    else
        return Expr(ex.head, map(translate_blocks, ex.args)...)
    end
end


# 2. The @send Macro
macro send(receiver, args...)
    rec = translate_blocks(receiver)
    
    # Case 1: Pure Unary Message (e.g. @send dog speak)
    if length(args) == 1 && args[1] isa Symbol
        return esc(:( send($rec, $(QuoteNode(args[1]))) ))
    end

    # Case 2: Keyword or Multi-Keyword Message
    msg_name = ""
    msg_args = []
    
    for arg in args
        if arg isa QuoteNode && arg.value isa Symbol
            sym_str = string(arg.value)
            if isempty(msg_name)
                msg_name = sym_str
            else
                msg_name *= uppercasefirst(sym_str)
            end
        else
            push!(msg_args, translate_blocks(arg))
        end
    end
    
    # Assembles the final call to the send function
    return esc(:( send($rec, $(QuoteNode(Symbol(msg_name))), $(msg_args...)) ))
end