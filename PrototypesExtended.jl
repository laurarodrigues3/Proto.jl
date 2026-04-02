# PrototypesExtended.jl
include("Prototypes.jl")

# 1. Criar o protótipo base global Class
const Class = object()

# :instance_prototype atua como o molde (blueprint) que armazenará os métodos da classe
set_slot!(Class, :instance_prototype, object())

# :subclass cria uma nova classe que herda da atual
set_slot!(Class, :subclass, (self) -> begin
    # A subclasse é um clone da classe atual
    new_class = clone(self)
    # O molde das instâncias da subclasse é um clone do molde da superclasse (para herdar os métodos!)
    set_slot!(new_class, :instance_prototype, clone(self.instance_prototype))
    return new_class
end)

# :new instancia a classe a partir do seu molde
set_slot!(Class, :new, (self) -> begin
    # Instanciar é apenas clonar o molde (blueprint) da classe
    return clone(self.instance_prototype)
end)

# :define_method adiciona novos métodos ao molde da classe
set_slot!(Class, :define_method, (self, name::Symbol, func::Function) -> begin
    # Define o método no molde para que todas as instâncias (clones) o recebam
    set_slot!(self.instance_prototype, name, func)
    return self
end)


# =====================================================================
# Demonstração e Teste
# =====================================================================
println("======================================================")
println("Demonstração: Sistema de Classes construído por Protótipos")
println("======================================================")

# 1. Criar uma classe Base 'Animal'
Animal = @send Class subclass
@send Animal :define_method Symbol("speak") [self | "I am an abstract animal!"]

# Adicionar um método genérico que todos os animais herdam a partir da superclasse
@send Animal :define_method Symbol("eat") [self, food | "Mmm, eating " * food]

# 2. Criar uma subclasse 'Dog'
Dog = @send Animal subclass
# Fazer 'override' do método :speak
@send Dog :define_method Symbol("speak") [self | "Woof! Woof!"]

# 3. Criar uma subclasse 'Cat'
Cat = @send Animal subclass
# Fazer 'override' do método :speak
@send Cat :define_method Symbol("speak") [self | "Meow!"]

# 4. Instanciar as classes (criar objetos a partir das suas fábricas)
animal_instance = @send Animal new
dog_instance = @send Dog new
cat_instance = @send Cat new

# 5. Testar os comportamentos
println("Animal diz:   ", @send animal_instance speak)
println("Dog diz:      ", @send dog_instance speak)
println("Cat diz:      ", @send cat_instance speak)

println("\n--- Teste de Herança ---")
# Apesar do 'Dog' e 'Cat' fazerem override do ':speak', eles herdam o ':eat' da superclasse 'Animal' via a cadeia do instance_prototype
println("Dog a comer:  ", @send dog_instance :eat "a bone")
println("Cat a comer:  ", @send cat_instance :eat "a fish")

println("\n======================================================")
println("Todos os testes funcionaram com sucesso!")

# =====================================================================
# Extensão 2: Object Browser
# =====================================================================

function browser(obj::Object)
    current_obj = obj
    while true
        println("\n"^3)
        println("╔════════════════════════════════════════╗")
        println("║              OBJECT BROWSER            ║")
        println("╚════════════════════════════════════════╝")
        println("Navegue pela hierarquia do sistema de protótipos.")
        println("Introduza o número do pai para subir na cadeia.")
        println("Introduza 0 para fechar a ferramenta.")
        println("-"^42)
        
        # Identificação do Objeto Atual
        obj_name = "Objeto Anónimo"
        try
            if has_slot(current_obj, :name)
                obj_name = get_slot(current_obj, :name)
            elseif has_slot(current_obj, :type)
                obj_name = get_slot(current_obj, :type)
            end
        catch
        end
        
        if current_obj === lobby
            println("A Inspecionar: Lobby (Root)")
        else
            println("A Inspecionar: [ $obj_name ]")
        end
        println("-"^42)
        
        # 1. Mostrar os Slots Locais
        slots = own_slots(current_obj)
        if isempty(slots)
            println(" Slots Locais: (Nenhum)")
        else
            println(" Slots Locais:")
            println("  NOME           | VALOR")
            println("  ---------------|-----------------------")
            for name in slots
                val = get_slot(current_obj, name)
                # Formatar alinhamento
                name_str = rpad(string(name), 14)
                if val isa Function
                    println("  $name_str | <function>")
                else
                    val_str = repr(val)
                    if length(val_str) > 20
                        val_str = val_str[1:17] * "..."
                    end
                    println("  $name_str | $val_str")
                end
            end
        end
        println("-"^42)
        
        # 2. Mostrar os Pais (Parents)
        parents_list = get_parents(current_obj)
        if isempty(parents_list)
            println(" Pais: (Nenhum - Topo da Cadeia)")
        else
            println(" Pais na Cadeia de Delegação:")
            for (idx, p) in enumerate(parents_list)
                if p === lobby
                    println("  [$idx] Lobby (Root)")
                else
                    p_name = "Pai Object"
                    try
                        if has_slot(p, :name)
                            p_name = get_slot(p, :name)
                        elseif has_slot(p, :type)
                            p_name = get_slot(p, :type)
                        end
                    catch
                    end
                    println("  [$idx] $p_name (Slots listados: $(length(own_slots(p))))")
                end
            end
        end
        println("="^42)
        
        # 3. Ler Input e Navegar
        print("Opção » ")
        input_str = strip(readline())
        
        if input_str == "0"
            println("\n A fechar o Object Browser.\n")
            break
        end
        
        idx = tryparse(Int, input_str)
        if idx !== nothing && 1 <= idx <= length(parents_list)
            current_obj = parents_list[idx]
        else
            println("\n[!] Input inválido. Tente apontar para o ID do parent.")
            sleep(1.5)
        end
    end
end

# =====================================================================
# Teste Interativo do Object Browser
# =====================================================================
browser_test_animal = object(type="Animal Prototype", legs=4, breathe=(self) -> "Breathing...")
browser_test_dog = clone(browser_test_animal, type="Dog Prototype", tail=true, bark=(self) -> "Woof!")
browser_test_puppy = clone(browser_test_dog, type="Puppy Instance", name="Rex", age=1)

println("\nA arrancar o Object Browser...")
browser(browser_test_puppy)
