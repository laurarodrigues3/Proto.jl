# Prototypes.jl - Phase 1

##################Phase 1##################


#Defining Object concept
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

# Creates a new object delegating to lobby with "otherfields" fields and values '2.'
function object(; otherfields...) #otherfields será um array com os campos e valores passados nos argumentos da função
    # 1. New object delegating to lobby
    obj = Object(Dict{Symbol, Any}(), [lobby]) #cria um objeto com slots vazios e delegando para lobby
    
    # 2. Fill local slots from otherfields
    for (key, value) in otherfields
        set_slot!(obj, key, value) #adiciona os campos e valores ao objeto
    end
    
    return obj
end

# Creates a new object delegating to proto
function clone(original::Object; otherfields...)
    clone = Object(Dict{Symbol, Any}(), [original]) #cria um objeto com slots vazios e delegando para original
    
    for (key, value) in otherfields
        set_slot!(clone, key, value) #adiciona os campos e valores ao objeto
    end
    
    return clone
end

# Checks for slot existence in object or parents (depth-first, left-to-right)
function has_slot(obj::Object, name::Symbol)
    # 1. Local check
    if has_own_slot(obj, name)
        return true
    end
    
    # 2. Check parents, porque nao encontrou no objeto em si
    for parent in obj.parents
        if has_slot(parent, name) #se encontrar no pai, retorna true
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

##################Phase 2##################

# 1. Property Overloading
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

# 2. Function send
function send(obj::Object, msg::Symbol, args...)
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

# Helper for isA
function is_in_delegation_chain(obj::Object, proto::Object)
    if obj === proto
        return true
    end
    for p in obj.parents
        if is_in_delegation_chain(p, proto)
            return true
        end
    end
    return false
end

# 3. Filling the lobby
lobby.doesNotUnderstand = (self, msg, args...) -> error("Object does not understand message :$msg")
lobby.clone = (self) -> clone(self)
lobby.isA = (self, proto) -> is_in_delegation_chain(self, proto)
lobby.respondsTo = (self, msg) -> has_slot(self, msg)
