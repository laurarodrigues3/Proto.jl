# test_1.jl
include("Prototypes.jl")

# Conjunto de testes
function run_tests()
    println("A correr testes para a Fase 1...")
    
    # 1. Testar criação básica de objeto e acesso aos slots
    point = object(x=1, y=2)
    @assert get_slot(point, :x) == 1
    @assert get_slot(point, :y) == 2
    println("✓ Criação básica de objeto e acesso aos slots")

    # 2. Testar clonagem e delegação
    point3d = clone(point, z=0)
    @assert get_slot(point3d, :x) == 1
    @assert get_slot(point3d, :y) == 2
    @assert get_slot(point3d, :z) == 0
    println("✓ Clonagem e delegação")

    # 3. Testar has_slot
    @assert has_slot(point3d, :x) == true
    @assert has_slot(point3d, :z) == true
    @assert has_slot(point3d, :w) == false
    println("✓ has_slot")

    # 4. Testar own_slots
    @assert :z in own_slots(point3d)
    @assert !(:x in own_slots(point3d))
    println("✓ own_slots")

    # 5. Testar set_slot!
    set_slot!(point3d, :x, 10)
    @assert get_slot(point3d, :x) == 10
    @assert get_slot(point, :x) == 1 # O original deve permanecer inalterado
    println("✓ override do set_slot!")

    println("Todos os testes passaram!")
end

run_tests()
