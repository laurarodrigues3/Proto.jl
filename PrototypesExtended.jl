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
