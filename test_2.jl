# 1. Testar Sintaxe de Propriedades (obj.x)
println("--- Teste 1: Propriedades ---")
point = object(x=1, y=2)
println(point.x) # Esperado: 1
point.x = 10
println(point.x) # Esperado: 10

# 2. Testar Passagem de Mensagens (send sem argumentos extra)
println("\n--- Teste 2: Send Básico ---")
dog = object(
    name="Rex",
    speak=(self) -> "$(self.name) says: Woof!"
)
println(send(dog, :speak)) # Esperado: "Rex says: Woof!"
println(send(dog, :name))  # Esperado: "Rex"

# 3. Testar Send com argumentos adicionais
println("\n--- Teste 3: Send com Argumentos ---")
calculator = object(
    value=0,
    add=(self, n) -> (self.value += n; self),
    sub=(self, n) -> (self.value -= n; self)
)
send(calculator, :add, 10)
send(calculator, :sub, 3)
println(calculator.value) # Esperado: 7

# 4. Testar Defaults do Lobby (isA, respondsTo, clone)
println("\n--- Teste 4: Lobby Defaults ---")
animal = object(legs=4)
dog2 = clone(animal, name="Boby", speak=(self) -> "$(self.name) says: Woof!")
boby_clone = send(dog2, :clone)

println(send(boby_clone, :isA, dog2))       # Esperado: true
println(send(boby_clone, :isA, animal))     # Esperado: true
println(send(boby_clone, :isA, object()))   # Esperado: false

println(send(boby_clone, :respondsTo, :speak)) # Esperado: true
println(send(boby_clone, :respondsTo, :fly))   # Esperado: false

# 5. Testar o doesNotUnderstand (Descomenta a linha abaixo para testar)
println("\n--- Teste 5: doesNotUnderstand ---")
# send(dog, :fly) 
# Esperado: ERROR: Object does not understand message :fly