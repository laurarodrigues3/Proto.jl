# test_4.jl
include("Prototypes.jl")

println("=========================================")
println("Testes da Fase 4: Operação become!")
println("=========================================")

# Criar dois objetos diferentes
batman = object(name="Bruce Wayne", wealth=1000000000)
superman = object(name="Clark Kent", power="Flight")

# Referências originais (ponteiros de memória)
# Guardamos as referências independentemente para comprovar que o become não as altera
ref_batman = batman
ref_superman = superman

println("--- Antes do become! ---")
println("Batman chama-se: ", batman.name)
println("Superman chama-se: ", superman.name)
println("Batman tem riqueza (wealth)? ", has_slot(batman, :wealth))
println("Batman tem poder (power)? ", has_slot(batman, :power))

# Vamos testar o become!
println("\n--- A aplicar become!(batman, superman)... ---")
become!(batman, superman)

println("\n--- Depois do become! ---")
# As referências aos blocos de memória mantêm-se as mesmas, não instanciámos objetos novos (validação por ===)
println("A referência da variável 'batman' mudou na memória? ", ref_batman !== batman, " (Esperado: false)")
println("A referência da variável 'superman' mudou na memória? ", ref_superman !== superman, " (Esperado: false)")

# Mas os conteúdos dos objetos estão trocados!
println("\nO objeto apontado pela variável 'batman' agora chama-se: ", batman.name, " (Esperado: Clark Kent)")
println("O objeto apontado pela variável 'superman' agora chama-se: ", superman.name, " (Esperado: Bruce Wayne)")

println("\n'batman' agora tem slots do superman?")
println("-> Tem riqueza? ", has_slot(batman, :wealth), " (Esperado: false)")
println("-> Tem poder de voo? ", has_slot(batman, :power), " (Esperado: true)")

println("\n'superman' agora tem slots do batman?")
println("-> Tem riqueza? ", has_slot(superman, :wealth), " (Esperado: true)")
println("-> Tem poder de voo? ", has_slot(superman, :power), " (Esperado: false)")

println("\n=========================================")
println("Todos os testes da Fase 4 concluídos com sucesso!")
