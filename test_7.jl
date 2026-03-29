# test_7.jl
include("Prototypes.jl")

println("=========================================")
println("Testes da Fase 7: A Macro @send")
println("=========================================")

dog = object(
    name="Rex",
    speak=(self) -> "$(self.name) says: Woof!",
    rename=(self, new_name) -> (self.name = new_name; self)
)

println("\n--- Teste 1: Mensagens Unárias e Keyword ---")
res_unary = @send dog name
println("@send unário funciona? ", res_unary == "Rex", " (Esperado: true)")

res_unary2 = @send dog speak
println("@send unário (método) funciona? ", res_unary2 == "Rex says: Woof!", " (Esperado: true)")

@send dog :rename "Max"
res_key = @send dog name
println("@send keyword funciona? ", res_key == "Max", " (Esperado: true)")

println("\n--- Teste 2: Multi-keyword Concatenation ---")
res_multi = @send true_obj :ifTrue ["positive"] :ifFalse ["negative"]
println("@send multi-keyword (:ifTrueIfFalse) com true_obj? ", res_multi == "positive", " (Esperado: true)")

res_multi2 = @send false_obj :ifTrue ["positive"] :ifFalse ["negative"]
println("@send multi-keyword (:ifTrueIfFalse) com false_obj? ", res_multi2 == "negative", " (Esperado: true)")

println("\n--- Teste 3: Block Literals (Sintaxe de Parênteses Retos) ---")
res_block0 = @send [2 + 3] value
println("Block zero argumentos [2 + 3]? ", res_block0 == 5, " (Esperado: true)")

res_block1 = @send [x | x * 2] :value 5
println("Block um argumento [x | x * 2]? ", res_block1 == 10, " (Esperado: true)")

res_block2 = @send [x, y | (x + y)] :value 3 4
println("Block dois argumentos [x, y | x + y]? ", res_block2 == 7, " (Esperado: true)")

let vals = Int[]
    @send 5 :do [i | push!(vals, i)]
    println("Integração @send com :do? ", vals == [0, 1, 2, 3, 4], " (Esperado: true)")
end

let n = 1, total = 0
    @send [n <= 5] :whileTrue [total += n; n += 1]
    println("Integração @send com :whileTrue e multi-statement block? ", total == 15, " (Esperado: true)")
end

let count = 0
    @send 3 :timesRepeat [count += 1]
    println("Integração @send com :timesRepeat? ", count == 3, " (Esperado: true)")
end

println("\n--- Teste 4: Exemplos Complexos ---")
res_inject = @send @send(1, :to, 5) :inject 0 :into [acc, x | (acc + x)]
println("Multi-keyword :inject :into concatena para :injectInto? ", res_inject == 15, " (Esperado: true)")

println("\n=========================================")
println("Todos os testes da Fase 7 concluídos!")
