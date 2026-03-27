# test_5.jl
include("Prototypes.jl")

println("=========================================")
println("Testes da Fase 5: Traits")
println("=========================================")

# 1. Testar criação de trait
println("\n--- Teste 1: trait() ---")
t1 = trait(a=1, b=2, method=(self) -> "Sou o Trait 1")
println("Trait instanciado como Object? ", t1 isa Object, " (Esperado: true)")
println("Tem slot 'a'? ", t1.a == 1, " (Esperado: true)")
println("Tem slot 'method'? ", send(t1, :method) == "Sou o Trait 1", " (Esperado: true)")

# 2. Testar use_trait!
println("\n--- Teste 2: use_trait!() ---")
obj1 = object(a=100) # já tem o slot 'a'
use_trait!(obj1, t1)
println("O slot 'a' do objeto NÃO foi sobrescrito? ", obj1.a == 100, " (Esperado: true)")
println("O slot 'b' foi adicionado do trait? ", obj1.b == 2, " (Esperado: true)")
println("O 'method' foi adicionado do trait? ", send(obj1, :method) == "Sou o Trait 1", " (Esperado: true)")

# 3. Testar compose_traits (Sem Conflitos)
println("\n--- Teste 3: compose_traits() sem conflitos ---")
t2 = trait(c=3, d=4)
t_composed_no_conflict = compose_traits(t1, t2)
println("Slot 'a' está no trait composto? ", t_composed_no_conflict.a == 1, " (Esperado: true)")
println("Slot 'c' está no trait composto? ", t_composed_no_conflict.c == 3, " (Esperado: true)")

# 4. Testar compose_traits (Com Conflitos e com ERRO)
println("\n--- Teste 4: compose_traits() COM conflitos (lançamento de erro) ---")
t3 = trait(b=99, e=5) # 'b' entra em conflito com t1 (valor 2 vs 99)
try
    compose_traits(t1, t3)
    println("ALERTA: Operação com conflitos não lançou erro!")
catch e
    if isa(e, ErrorException)
        println("Erro capturado com sucesso: \"", e.msg, "\"")
        println("A mensagem de erro é a correta? ", e.msg == "Trait conflict on: b", " (Esperado: true)")
    else
        println("Lançou um erro, mas não um ErrorException normal.")
    end
end

# 5. Testar compose_traits (Com Conflitos, mas RESOLVIDOS)
println("\n--- Teste 5: compose_traits() com resolução do dicionário ---")
resolved_trait = compose_traits(t1, t3; resolve=Dict(:b => 999))
println("O conflito no slot 'b' foi resolvido para 999? ", resolved_trait.b == 999, " (Esperado: true)")
println("Os slots restantes não-conflituosos sobreviveram? ")
println("  - Slot 'a' == 1: ", resolved_trait.a == 1, " (Esperado: true)")
println("  - Slot 'e' == 5: ", resolved_trait.e == 5, " (Esperado: true)")

println("\n=========================================")
println("Todos os testes da Fase 5 decorreram e concluíram com sucesso!")
