# test_3.jl
include("Prototypes.jl")

println("=========================================")
println("Testes da Fase 3: Gestão de Pais")
println("=========================================")

# Criar objetos base para testar
obj1 = object(name="Object 1", value=10)
obj2 = object(name="Object 2", value=20)
obj3 = object(name="Object 3", value=30)

# Objeto principal
main_obj = object(name="Main Object")

# 1. Testar get_parents (inicialmente delega no lobby)
println("\n--- Teste 1: get_parents() ---")
parents_inicial = get_parents(main_obj)
println("Quantidade de pais iniciais (esperado 1, que é o lobby): ", length(parents_inicial))
println("Pai inicial é o lobby? ", parents_inicial[1] === lobby)

# 2. Testar set_parents!
println("\n--- Teste 2: set_parents!() ---")
set_parents!(main_obj, obj1, obj2)
parents_after_set = get_parents(main_obj)
println("Quantidade de pais após set_parents! (esperado 2): ", length(parents_after_set))
println("Primeiro pai é obj1? ", parents_after_set[1] === obj1)
println("Segundo pai é obj2? ", parents_after_set[2] === obj2)

# Varrer delegações para confirmar as prioridades da esquerda para a direita
# obj1 tem prioridade (valor 10) em relação ao obj2 (valor 20)
println("Valor herdado (esperado de obj1 -> 10): ", main_obj.value)

# 3. Testar add_parent!
println("\n--- Teste 3: add_parent!() ---")
add_parent!(main_obj, obj3)
parents_after_add = get_parents(main_obj)
println("Quantidade de pais após add_parent! (esperado 3): ", length(parents_after_add))
println("Último pai é obj3? ", parents_after_add[end] === obj3)

# 4. Testar remove_parent!
println("\n--- Teste 4: remove_parent!() ---")
remove_parent!(main_obj, obj1)
parents_after_remove = get_parents(main_obj)
println("Quantidade de pais após remover obj1 (esperado 2): ", length(parents_after_remove))
println("Novo primeiro pai deve ser obj2: ", parents_after_remove[1] === obj2)

# Como o obj1 foi removido, o slot 'value' deve ser agora encontrado no obj2
println("Novo valor herdado (esperado de obj2 -> 20): ", main_obj.value)

println("\nTodos os testes da Fase 3 concluídos!")
