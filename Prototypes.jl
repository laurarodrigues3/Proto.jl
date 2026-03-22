# Prototypes.jl - Phase 1

mutable struct Object
    slots::Dict{Symbol, Any}
    parents::Vector{Object}

    # Internal constructor for an empty object
    function Object()
        new(Dict{Symbol, Any}(), Object[])
    end
    
    # Internal constructor with slots and parents
    function Object(slots::Dict{Symbol, Any}, parents::Vector{Object})
        new(slots, parents)
    end
end

# The root object of the system
const lobby = Object()

# Checks if the object has the slot directly defined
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

# Creates a new object delegating to lobby
function object(; kwargs...)
    # 1. New object delegating to lobby
    obj = Object(Dict{Symbol, Any}(), [lobby])
    
    # 2. Fill local slots from kwargs
    for (key, value) in kwargs
        set_slot!(obj, key, value)
    end
    
    return obj
end

# Creates a new object delegating to proto
function clone(proto::Object; kwargs...)
    obj = Object(Dict{Symbol, Any}(), [proto])
    
    for (key, value) in kwargs
        set_slot!(obj, key, value)
    end
    
    return obj
end

# Checks for slot existence in object or parents (depth-first, left-to-right)
function has_slot(obj::Object, name::Symbol)
    # 1. Local check
    if has_own_slot(obj, name)
        return true
    end
    
    # 2. Check parents
    for parent in obj.parents
        if has_slot(parent, name)
            return true
        end
    end
    
    return false
end

# Retrieves slot value from object or parents
function get_slot(obj::Object, name::Symbol)
    # 1. Local check
    if has_own_slot(obj, name)
        return obj.slots[name]
    end
    
    # 2. Delegate to parents
    for parent in obj.parents
        if has_slot(parent, name)
            # We use has_slot to check before get_slot to follow the same DFS order
            # though it might be slightly inefficient, it's safer for now.
            # Actually, to be correct, we should return the value from the first parent that has it.
            return get_slot(parent, name)
        end
    end
    
    # Not found
    error("Slot not found: $name") 
end
