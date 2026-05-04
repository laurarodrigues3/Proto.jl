# Proto.jl 

[![Language: Julia](https://img.shields.io/badge/Language-Julia_1.12-9558B2.svg)](https://julialang.org/)

**Proto.jl** is a pure, prototype-based object-oriented programming system built from the ground up in Julia. 

Inspired by pioneering languages like **Self** and **Smalltalk**, this project abandons the traditional Class-based architecture. Instead, it proves that fundamental object-oriented paradigms—polymorphism, encapsulation, and inheritance—can emerge elegantly from just two minimalistic primitives: **Cloning** and **Delegation**.

## Key Features

- **Pure Prototype Paradigm:** No classes! New objects are spawned by cloning existing ones (prototypes).
- **Dynamic Delegation:** Objects dynamically delegate unresolved messages to one or multiple parent objects, searched depth-first, left-to-right. 
- **Message Passing Architecture:** Methods and properties are both unified under a single slot-based message passing interface (`send(obj, :message)`).
- **Control Flow as Messages:** Following the Smalltalk tradition, control structures (like `if`, `while`, `for`) are not hardcoded keywords native to Julia. They are purely implemented as messages passed to Boolean and Block runtime objects (e.g., `:ifTrue`, `:whileTrue`).
- **Trait Composition:** Encapsulate reusable behavior outside the delegation hierarchy, complete with complex conflict resolution handling.
- **Dynamic Object Evolution (`become!`):** Dynamically swap the identity and behavior of objects in memory at runtime without changing references.
- **Smalltalk-Style Syntax:** Includes a custom Julia macro (`@send`) that enables multi-keyword message concatenation and block closures directly in Julia, providing an idiomatic and beautiful developer experience.

## Extensions Showcase

This project ships with an extended feature set found in `PrototypesExtended.jl`, demonstrating advanced architectural patterns built on top of the prototype layer:

*   **Emergent Class System:** A fully functional **Class-based layer** implemented dynamically *on top* of the prototype system, proving that classes are merely a design pattern that can be built using prototypes.
*   **Interactive Object Browser:** A custom console-based REPL tool used to visually traverse the delegation hierarchy, inspect slots, and debug complex prototype structures in real-time.

## Code Examples

### Basic Cloning, Delegation, and Message Passing

```julia
include("Prototypes.jl")

# Root prototypes
animal = object(speak = (self) -> "...")

dog = clone(animal, 
            name = "Rex", 
            speak = (self) -> "$(self.name) says: Woof!")

send(dog, :speak)  # Output: "Rex says: Woof!"
```

### Smalltalk-Style Syntax and Control Flow

Control flow is achieved gracefully via message passing to runtime Boolean primitives using the custom `@send` macro.

```julia
let n = 1, total = 0
    # Equivalent to a traditional "while" block, built via messages!
    @send [n <= 5] :whileTrue [
        total += n
        n += 1
    ]
    println(total) # Output: 15
end
```

### Advanced Fallback Hooks (`doesNotUnderstand`)

Like in Ruby's `method_missing` or Smalltalk, you can dynamically intercept unrecognized messages to build proxies or synthesize methods at runtime.

```julia
proxy = object(
    target = dog,
    doesNotUnderstand = (self, msg, args...) -> begin
        println("Intercepted & Forwarding :$msg to target!")
        send(self.target, msg, args...)
    end
)

send(proxy, :speak)
# Output: Intercepted & Forwarding :speak to target!
# Output: "Rex says: Woof!"
```

## Architecture Overview

At its core, everything in `Proto.jl` revolves around the `Object` data structure, mapped with dictionaries for slots and arrays for dynamic multi-parent delegation. 
When a message cannot be resolved in its local scope, the object traverses its ancestors. If the top of the chain (the `lobby` root) is reached with no resolution, it dynamically falls back to the interceptable `doesNotUnderstand` routine.

By converting Julia numbers, booleans, and functions lazily into corresponding prototype wrappers (`to_object`), the system creates an elegant operational sandbox that mirrors deep conceptual OOP mechanics.

## Getting Started

### Prerequisites
- [Julia 1.12+](https://julialang.org/downloads/)

### Running
```bash
julia Prototypes.jl
```

For the extended features (emergent class system, object browser):
```bash
julia PrototypesExtended.jl
```
