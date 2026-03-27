# test_6.jl
include("Prototypes.jl")

println("=========================================")
println("Testes da Fase 6: Ponte Base e Controlo de Fluxo")
println("=========================================")

# 1. Testar Objetos Booleanos
println("\n--- Teste 1: Booleanos (true_obj e false_obj) ---")
# true_obj
println("send(true, :ifTrue, ...) devolve bloco? ", send(true, :ifTrue, () -> "bloco-verdade") == "bloco-verdade", " (Esperado: true)")
println("send(true, :ifFalse, ...) devolve nothing? ", send(true, :ifFalse, () -> "bloco-falso") === nothing, " (Esperado: true)")
println("send(true, :not) devolve false_obj? ", send(true, :not) === false_obj, " (Esperado: true)")
println("send(true, :and, false) devolve false_obj? ", send(true, :and, false) === false_obj, " (Esperado: true)")
println("send(true, :or, false) devolve true_obj? ", send(true, :or, false) === true_obj, " (Esperado: true)")

# false_obj
println("send(false, :ifTrue, ...) devolve nothing? ", send(false, :ifTrue, () -> "bloco-verdade") === nothing, " (Esperado: true)")
println("send(false, :ifFalse, ...) devolve bloco? ", send(false, :ifFalse, () -> "bloco-falso") == "bloco-falso", " (Esperado: true)")
println("send(false, :not) devolve true_obj? ", send(false, :not) === true_obj, " (Esperado: true)")

# ifTrueIfFalse
println("send(true, :ifTrueIfFalse, ...) correto? ", send(true, :ifTrueIfFalse, () -> "T", () -> "F") == "T", " (Esperado: true)")
println("send(false, :ifTrueIfFalse, ...) correto? ", send(false, :ifTrueIfFalse, () -> "T", () -> "F") == "F", " (Esperado: true)")

# 2. Testar Blocos (Functions) e Ciclos while
println("\n--- Teste 2: Blocos e Ciclos whileTrue / whileFalse ---")
b_obj = to_object(() -> 5 + 5)
println("O slot :value do bloco funciona? ", send(b_obj, :value) == 10, " (Esperado: true)")

let n = 1, total = 0
    # equivale a: while n <= 5; total += n; n += 1; end
    send(() -> n <= 5, :whileTrue, () -> begin
        total += n
        n += 1
    end)
    println("whileTrue iterou corretamente (total == 15)? ", total == 15, " (Esperado: true)")
end

let n = 1, total = 0
    send(() -> n > 5, :whileFalse, () -> begin
        total += n
        n += 1
    end)
    println("whileFalse iterou corretamente (total == 15)? ", total == 15, " (Esperado: true)")
end

# 3. Testar Números
println("\n--- Teste 3: Números (:to, :do, :timesRepeat) ---")
r_obj = send(1, :to, 5)
println("Mensagem :to retorna AbstractRange 1:5? ", r_obj == 1:5, " (Esperado: true)")

let vals = []
    send(4, :do, i -> push!(vals, i)) 
    # iterator do range passa indices (0 a 3)
    println("Mensagem :do num Number itera 0 a n-1? ", vals == [0, 1, 2, 3], " (Esperado: true)")
end

let count = 0
    send(3, :timesRepeat, () -> count += 1)
    println("Mensagem :timesRepeat num Number roda n vezes? ", count == 3, " (Esperado: true)")
end

# 4. Testar AbstractRange
println("\n--- Teste 4: Ranges (:do, :collect, :select, :injectInto, :by) ---")

println("Mensagem :collect em 1:5 retorna Array [1,2,3,4,5]? ", send(1:5, :collect) == [1, 2, 3, 4, 5], " (Esperado: true)")

res_sel = send(1:10, :select, x -> x % 2 == 0)
println("Mensagem :select em 1:10 pares retorna [2,4,6,8,10]? ", res_sel == [2, 4, 6, 8, 10], " (Esperado: true)")

res_inj = send(1:5, :injectInto, 0, (acc, x) -> acc + x)
println("Mensagem :injectInto 1 a 5 com soma inicial 0 retorna 15? ", res_inj == 15, " (Esperado: true)")

res_by = send(send(1:10, :by, 3), :collect)
println("Mensagem :by com passo 3 em 1:10 retorna [1,4,7,10]? ", res_by == [1, 4, 7, 10], " (Esperado: true)")

println("\n=========================================")
println("Todos os testes da Fase 6 concluídos!")
