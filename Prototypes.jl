# Prototypes.jl

# Phase 1: Core Object System - Base object structure, root lobby, and slot management.

# Defines the Object concept
mutable struct Object
    slots::Dict{Symbol,Any}
    parents::Vector{Object}

    function Object()
        new(Dict{Symbol,Any}(), Object[])
    end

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
function object(; otherfields...)
    obj = Object(Dict{Symbol,Any}(), [lobby])
    for (key, value) in otherfields
        set_slot!(obj, key, value)
    end
    return obj
end

# Creates a new object that delegates to the original prototype
function clone(original::Object; otherfields...)
    cloned_obj = Object(Dict{Symbol,Any}(), [original])
    for (key, value) in otherfields
        set_slot!(cloned_obj, key, value)
    end
    return cloned_obj
end

# Checks for the existence of the slot in the object itself or in its parents (depth-first search)
function has_slot(obj::Object, name::Symbol)
    if has_own_slot(obj, name)
        return true
    end
    
    for parent in obj.parents
        if has_slot(parent, name)
            return true
        end
    end
    
    return false
end

# Gets the slot value from the object itself or from its parents
function get_slot(obj::Object, name::Symbol)
    if has_own_slot(obj, name)
        return obj.slots[name]
    end

    for parent in obj.parents
        if has_slot(parent, name)
            return get_slot(parent, name)
        end
    end

    error("Slot not found: $name")
end

# Phase 2: Property Overloading & Message Passing - Dot syntax handling and method dispatching.

# Property Overloading (Override of Julia's original getproperty and setproperty!)
function Base.getproperty(obj::Object, sym::Symbol)
    if sym === :slots || sym === :parents
        return getfield(obj, sym)
    else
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

# Message dispatch function
function send(raw_obj::Any, msg::Symbol, args...)
    obj = to_object(raw_obj)
    if has_slot(obj, msg)
        val = get_slot(obj, msg)
        if isa(val, Function)
            return val(obj, args...)
        else
            return val
        end
    else
        return send(obj, :doesNotUnderstand, msg, args...)
    end
end

# Recursively checks if the 'original' object is in the hierarchy (delegation chain) of 'obj'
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

# Lobby initialization (all objects inherit these shared methods)
lobby.doesNotUnderstand = (self, msg, args...) -> error("Object does not understand message :$msg")
lobby.clone = (self) -> clone(self)
lobby.isA = (self, proto) -> is_in_delegation_chain(self, proto)
lobby.respondsTo = (self, msg) -> has_slot(self, msg)

# Phase 3: Multiple Inheritance & Parent Management - Modifying the dynamic delegation chain.

# Returns the current vector of parents of the object
function get_parents(obj::Object)
    return obj.parents
end

# Adds the parent to the end of obj's vector of parents
function add_parent!(obj::Object, parent::Object)
    push!(obj.parents, parent)
    return obj
end

# Removes the exact reference of the parent from obj's vector of parents
function remove_parent!(obj::Object, parent::Object)
    filter!(p -> p !== parent, obj.parents)
    return obj
end

# Completely replaces the obj's list of parents with the passed objects
function set_parents!(obj::Object, parents::Object...)
    empty!(obj.parents)
    append!(obj.parents, parents)
    return obj
end

# Phase 4: Object Mutation - Swapping structural identity between two objects.

# Swaps the internal identity of two objects (slots and parents)
function become!(a::Object, b::Object)
    temp_slots = a.slots
    a.slots = b.slots
    b.slots = temp_slots

    temp_parents = a.parents
    a.parents = b.parents
    b.parents = temp_parents

    return a
end

# Phase 5: Trait System - Methods to define, use, and resolve conflicts when composing traits.

# A trait is just a normal object with methods in its slots
function trait(; methods...)
    return object(; methods...)
end

# Adds the trait's methods to the object which it previously didn't have (no override)
function use_trait!(obj::Object, trait::Object)
    for (name, value) in trait.slots
        if !has_own_slot(obj, name)
            set_slot!(obj, name, value)
        end
    end
    return obj
end

# Joins several traits into one new trait, detecting conflicts and resolving them
function compose_traits(traits::Object...; resolve=Dict())
    seen_slots = Dict{Symbol, Any}()
    conflicts = Set{Symbol}()

    for t in traits
        for (name, value) in t.slots
            if haskey(seen_slots, name)
                if seen_slots[name] !== value
                    push!(conflicts, name)
                end
            else
                seen_slots[name] = value
            end
        end
    end

    new_trait = trait()

    for (name, value) in seen_slots
        if name in conflicts
            if haskey(resolve, name)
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

# Phase 6: Control Structures & Extended Data - Prototype booleans, branches, loops, and ranges.

# Boolean prototype true (executes the block if true based on message passing)
const true_obj = object(
    ifTrue = (self, block) -> send(block, :value),
    ifFalse = (self, block) -> nothing,
    ifTrueIfFalse = (self, t_block, f_block) -> send(t_block, :value),
    not = (self) -> false_obj,
    and = (self, other) -> to_object(other),
    or = (self, other) -> self
)

# Boolean prototype false (executes the block if false based on message passing)
const false_obj = object(
    ifTrue = (self, block) -> nothing,
    ifFalse = (self, block) -> send(block, :value),
    ifTrueIfFalse = (self, t_block, f_block) -> send(f_block, :value),
    not = (self) -> true_obj,
    and = (self, other) -> self,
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

# Block loops (whileTrue / whileFalse)
function to_object(f::Function)
    return object(
        value = (self, args...) -> f(args...),
        
        whileTrue = (self, body_block) -> begin
            send(send(self, :value), :ifTrue, () -> begin 
                send(body_block, :value)
                send(self, :whileTrue, body_block)
            end)
        end,

        whileFalse = (self, body_block) -> begin
            send(send(self, :value), :ifFalse, () -> begin
                send(body_block, :value)
                send(self, :whileFalse, body_block)
            end)
        end
    )
end

function to_object(r::AbstractRange)
    return object(
        var"do" = (self, block) -> begin
            let current = first(r), fim = last(r), s = step(r)
                cmp = send(s > 0, :ifTrueIfFalse, () -> (<=), () -> (>=))
                send(() -> cmp(current, fim), :whileTrue, () -> begin
                    send(block, :value, current)
                    current += s
                end)
            end
        end,
        
        collect = (self) -> begin
            res = []
            send(self, :do, x -> push!(res, x))
            return res
        end,
        
        select = (self, pred) -> begin
            res = []
            send(self, :do, x -> send(send(pred, :value, x), :ifTrue, () -> push!(res, x)))
            return res
        end,
        
        injectInto = (self, initial, bin_op) -> begin
            acc = initial
            send(self, :do, x -> acc = send(bin_op, :value, acc, x))
            return acc
        end,
        
        by = (self, step_val) -> first(r):step_val:last(r)
    )
end

function to_object(n::Number)
    return object(
        to = (self, stop) -> n:stop,
        var"do" = (self, block) -> send(send(0, :to, n - 1), :do, block),
        timesRepeat = (self, block) -> send(send(1, :to, n), :do, i -> send(block, :value))
    )
end

# Phase 7: Syntactic Sugar - The @send macro and block literal translations.

# Helper Function for Block Transformation 
function translate_blocks(ex)
    if !(ex isa Expr)
        return ex
    end
    
    if ex.head == :vect || ex.head == :vcat || ex.head == :hcat
        if isempty(ex.args)
            return Expr(:->, Expr(:tuple), Expr(:block))
        end

        last_arg = ex.args[end]
        
        if last_arg isa Expr && last_arg.head == :call && last_arg.args[1] == :|
            params = ex.args[1:end-1]
            push!(params, last_arg.args[2])
            
            body = last_arg.args[3]
            body = body isa Expr && body.head == :block ? body : Expr(:block, body)
            
            return Expr(:->, Expr(:tuple, params...), translate_blocks(body))
        else
            body = length(ex.args) == 1 ? ex.args[1] : Expr(:block, ex.args...)
            return Expr(:->, Expr(:tuple), translate_blocks(body))
        end
    else
        return Expr(ex.head, map(translate_blocks, ex.args)...)
    end
end

# The @send Macro
macro send(receiver, args...)
    rec = translate_blocks(receiver)
    
    if length(args) == 1 && args[1] isa Symbol
        return esc(:( send($rec, $(QuoteNode(args[1]))) ))
    end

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
    
    return esc(:( send($rec, $(QuoteNode(Symbol(msg_name))), $(msg_args...)) ))
end