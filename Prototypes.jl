# Prototypes.jl 

################## Fase 1 ##################


# Define o conceito de Object
mutable struct Object
    slots::Dict{Symbol,Any}
    parents::Vector{Object}

    # Construtor interno para um objeto vazio
    function Object()
        new(Dict{Symbol,Any}(), Object[])
    end

    # Construtor interno com slots e pais (parents)
    function Object(slots::Dict{Symbol,Any}, parents::Vector{Object})
        new(slots, parents)
    end
end

# O objeto raiz do sistema
const lobby = Object()

# Verifica se o objeto tem o slot definido diretamente
function has_own_slot(obj::Object, name::Symbol)
    return haskey(obj.slots, name)
end

# Retorna a lista de slots definidos no objeto
function own_slots(obj::Object)
    return collect(keys(obj.slots))
end

# Adiciona ou modifica um slot localmente
function set_slot!(obj::Object, name::Symbol, value::Any)
    obj.slots[name] = value
    return value
end

# Cria um novo objeto que delega no lobby com os campos e valores passados em "otherfields"
function object(; otherfields...) # otherfields será um iterável de campos e valores passados nos argumentos da função (... - aceita qualquer número de argumentos)
    # 1. Novo objeto a delegar no lobby
    obj = Object(Dict{Symbol,Any}(), [lobby]) # cria um objeto com slots vazios e a delegar no lobby

    # 2. Preencher os slots locais a partir de otherfields
    for (key, value) in otherfields
        set_slot!(obj, key, value) # adiciona os campos e valores ao objeto
    end

    return obj
end

# Cria um novo objeto que delega no prototype original
function clone(original::Object; otherfields...)
    clone = Object(Dict{Symbol,Any}(), [original]) # cria um objeto com slots vazios e a delegar no original

    for (key, value) in otherfields
        set_slot!(clone, key, value) # adiciona os campos e valores ao objeto
    end

    return clone
end

# Verifica a existência do slot no próprio objeto ou nos pais (pesquisa em profundidade, da esquerda para a direita)
function has_slot(obj::Object, name::Symbol)
    # 1. Verificação local
    if has_own_slot(obj, name)
        return true
    end

    # 2. Procurar nos pais, porque não encontrou no próprio objeto
    for parent in obj.parents
        if has_slot(parent, name) # se encontrar no pai, retorna true
            return true
        end
    end

    return false
end

# Obtém o valor do slot a partir do próprio objeto ou dos pais
function get_slot(obj::Object, name::Symbol)
    # 1. Verificação local
    if has_own_slot(obj, name)
        return obj.slots[name]
    end

    # 2. Delegar para os pais
    for parent in obj.parents
        if has_slot(parent, name)
            # Utilizamos has_slot para verificar antes de get_slot para seguir a mesma ordem de procura (DFS)
            # embora possa ser um pouco ineficiente, é mais seguro por enquanto.
            # Na verdade, para estar totalmente correto, deveríamos retornar o valor do primeiro pai que o tenha.
            return get_slot(parent, name)
        end
    end

    # Não encontrado
    error("Slot not found: $name")
end

################## Fase 2 ##################

# 1. Sobrecarga de Propriedades (Override da função getproperty e setproperty! originais do julia)
function Base.getproperty(obj::Object, sym::Symbol)
    #Determina se devolve dicionario (slots)/lista (parents) ou se devolve uma var (eg: ponto.x)
    if sym === :slots || sym === :parents
        #se usasses obj.slots aqui dentro, o Julia chamaria getproperty outra vez, e o programa crashava com um stack overflow (loop infinito)
        #Devolve o dicionario ou entao a lista
        return getfield(obj, sym)
    else
        #devolve o valor do slot, ou entao chama o doesNotUnderstand
        return get_slot(obj, sym)
    end
end

function Base.setproperty!(obj::Object, sym::Symbol, value)
    if sym === :slots || sym === :parents
        return setfield!(obj, sym, value)
    else
        return set_slot!(obj, sym, value)
    end
end

# 2. Função send
function send(raw_obj::Any, msg::Symbol, args...)
    obj = to_object(raw_obj)
    if has_slot(obj, msg)
        val = get_slot(obj, msg)
        if isa(val, Function) #Verifica o tipo da variável
            return val(obj, args...) #Executa a função e passa o objeto como self
        else
            return val #Se não for função, devolve o valor
        end
    else
        return send(obj, :doesNotUnderstand, msg, args...) #Se não tiver o slot, chama o doesNotUnderstand
    end
end

# Verifica recursivamente se o objeto 'original' está na hierarquia (cadeia de delegação) de 'obj'.
# Exemplo Prático (O Caso do Boby):
# 1. Animal  (protótipo base) 
# 2. Cão     (pai: Animal)
# 3. Boby    (pai: Cão)
# 
# Se chamarmos is_in_delegation_chain(Boby, Animal):
# - Boby é Animal? Não. -> Procura nos pais (Cão).
# - Cão é Animal? Não.  -> Procura nos pais do Cão (Animal).
# - Animal é Animal? Sim! -> Retorna true.
function is_in_delegation_chain(obj::Object, original::Object)
    if obj === original
        return true
    end
    for p in obj.parents
        if is_in_delegation_chain(p, original)
            return true
        end
    end
    return false
end

# 3. Preenchimento do lobby, para que todos os objetos herdem os métodos do lobby, args recebidos + funcao a ser executada
lobby.doesNotUnderstand = (self, msg, args...) -> error("Object does not understand message :$msg")
lobby.clone = (self) -> clone(self)
lobby.isA = (self, proto) -> is_in_delegation_chain(self, proto)
lobby.respondsTo = (self, msg) -> has_slot(self, msg)

################## Fase 3 ##################

# Retorna o vetor de pais atual do objeto (obj.parents)
function get_parents(obj::Object)
    return obj.parents
end

# Adiciona o parent ao final do vetor de pais de obj
# A ordem de delegação resolve da esquerda para a direita, dando menor prioridade ao novo pai
# Retorna o próprio objeto atualizado
function add_parent!(obj::Object, parent::Object)
    push!(obj.parents, parent)
    return obj
end

# Remove a referência exata do parent do vetor de pais de obj
# A comparação é feita por identidade (!==)
# Retorna o próprio objeto atualizado
function remove_parent!(obj::Object, parent::Object)
    filter!(p -> p !== parent, obj.parents) # O filter remove elementos de um vetor que não satisfazem uma condição
    return obj
end

# Substitui completamente a lista de pais do obj pelos objetos passados
function set_parents!(obj::Object, parents::Object...)
    empty!(obj.parents)
    append!(obj.parents, parents)
    return obj
end

################## Fase 4 ##################

# Troca a identidade interna de dois objetos (slots e parents)
# As referências (ponteiros originais) mantêm-se iguais.
# Retorna o objeto 'a' modificado.
function become!(a::Object, b::Object)
    # 1. Trocar as referências dos slots
    temp_slots = a.slots
    a.slots = b.slots
    b.slots = temp_slots

    # 2. Trocar as referências dos parents
    temp_parents = a.parents
    a.parents = b.parents
    b.parents = temp_parents

    return a
end

################## Fase 5 ##################

# Um trait é apenas um objeto normal com métodos nos seus slots
function trait(; methods...)
    return object(; methods...)
end

# Adiciona os métodos do trait ao objeto que ele antes não tinha. Não substitui slots existentes
function use_trait!(obj::Object, trait::Object)
    for (name, value) in trait.slots
        if !has_own_slot(obj, name)
            set_slot!(obj, name, value)
        end
    end
    return obj
end

# Junta vários traits num só trait novo
# Deteta conflitos se dois traits definirem o mesmo slot e resolve-os usando o dicionário resolve
function compose_traits(traits::Object...; resolve=Dict())
    seen_slots = Dict{Symbol, Any}()
    conflicts = Set{Symbol}()

    # Identificar todos os slots e marcar os conflitos
    for t in traits
        for (name, value) in t.slots
            if haskey(seen_slots, name)
                if seen_slots[name] !== value # Se os valores/funções forem diferentes, há conflito
                    push!(conflicts, name)
                end
            else
                seen_slots[name] = value
            end
        end
    end

    # Criar um novo trait
    new_trait = trait()

    # Preencher os slots do novo trait e aplicar as resoluções onde necessário
    for (name, value) in seen_slots
        if name in conflicts
            if haskey(resolve, name) # Se houver resolução para o conflito dada pelo utilizador
                set_slot!(new_trait, name, resolve[name])
            else
                error("Trait conflict on: $name")
            end
        else
            set_slot!(new_trait, name, value)
        end
    end

    return new_trait
end

################## Fase 6 ##################

# protótipo booleano true (executa o bloco se for true com base na troca de mensagens)
const true_obj = object(
    ifTrue = (self, block) -> send(block, :value),
    ifFalse = (self, block) -> nothing,
    ifTrueIfFalse = (self, t_block, f_block) -> send(t_block, :value),
    not = (self) -> false_obj,
    # está a ser aplicada a lógica normal de AND e OR (false - 0, true - 1)
    and = (self, other) -> to_object(other),
    or = (self, other) -> self
)

# protótipo booleano false (executa o bloco se for false com base na troca de mensagens)
const false_obj = object(
    ifTrue = (self, block) -> nothing,
    ifFalse = (self, block) -> send(block, :value),
    ifTrueIfFalse = (self, t_block, f_block) -> send(f_block, :value),
    not = (self) -> true_obj,
    # está a ser aplicada a lógica normal de AND e OR (false - 0, true - 1)
    and = (self, other) -> self, #
    or = (self, other) -> to_object(other)
)

function to_object(x::Object)
    return x
end

function to_object(x::Bool)
    if x
        return true_obj
    else
        return false_obj
    end
end

# ciclos em blocos (whileTrue / whileFalse)
function to_object(f::Function)
    return object(
        value = (self, args...) -> f(args...), # executa a função
        
        whileTrue = (self, body_block) -> begin # executa o bloco se for verdade
            # Avalia a condição e envia a mensagem :ifTrue
            send(send(self, :value), :ifTrue, () -> begin 
                # Se for verdade, executa o corpo
                send(body_block, :value)
                # E chama recursivamente (o loop em si!)
                send(self, :whileTrue, body_block)
            end)
        end,

        whileFalse = (self, body_block) -> begin # executa o bloco se for falso
            # Avalia a condição e envia a mensagem :ifFalse
            send(send(self, :value), :ifFalse, () -> begin
                # Se for falso, executa o corpo
                send(body_block, :value)
                # E chama recursivamente
                send(self, :whileFalse, body_block)
            end)
        end
    )
end


function to_object(r::AbstractRange)
    return object(
        # itera sobre os elementos do range
        var"do" = (self, block) -> begin
            let current = first(r), fim = last(r), s = step(r)
                # Seleciona o comparador via mensagem do sistema de protótipos (sem ternário Julia)
                cmp = send(s > 0, :ifTrueIfFalse, () -> (<=), () -> (>=))
                send(() -> cmp(current, fim), :whileTrue, () -> begin
                    send(block, :value, current)
                    current += s
                end)
            end
        end,
        # transforma o range numa lista
        collect = (self) -> begin
            res = []
            send(self, :do, x -> push!(res, x))
            return res
        end,
        # filtra os elementos do range com base num predicado 
        select = (self, pred) -> begin
            res = []
            # o do é feito para iterar sobre os elemntos do range
            send(self, :do, x -> send(send(pred, :value, x), :ifTrue, () -> push!(res, x))) #se um elemento do range verificar o predicado, adiciona-o à lista
            # retorna lista filtrada
            return res
        end,
        
        #usado para reduzir o range a um único valor (usando um operador binário)
        injectInto = (self, initial, bin_op) -> begin
            acc = initial
            send(self, :do, x -> acc = send(bin_op, :value, acc, x))
            return acc
        end,
        # é criado um novo range com um passo diferente (ex: 1:10 -> 1:2:10)
        by = (self, step_val) -> first(r):step_val:last(r)
    )
end

function to_object(n::Number)
    return object(
        #cria um range de n até stop (ex: n=1, stop=10 -> 1:10)
        to = (self, stop) -> n:stop,
        
        # Iterador de 0 até n-1 (usa o to para criar o range e o do para iterar sobre o mesmo)
        var"do" = (self, block) -> send(send(0, :to, n - 1), :do, block),
        
        # Repete n vezes um bloco (uma função/método)
        timesRepeat = (self, block) -> send(send(1, :to, n), :do, i -> send(block, :value))
    )
end

################## Fase 7 ##################

# Função Auxiliar de Transformação de Blocos 
function translate_blocks(ex)
    if !(ex isa Expr)
        return ex
    end
    # Verifica se é um literal de bloco (sintaxe [ ... ])
    if ex.head == :vect || ex.head == :vcat || ex.head == :hcat
        if isempty(ex.args)
            # Se estiver vazio, retorna um bloco vazio
            return Expr(:->, Expr(:tuple), Expr(:block))
        end

        last_arg = ex.args[end]
        
        # O parser agrupa o | com os seus dois limitadores imediatos
        if last_arg isa Expr && last_arg.head == :call && last_arg.args[1] == :|
            params = ex.args[1:end-1]
            push!(params, last_arg.args[2]) # Extrai o último parâmetro preso ao `|`
            
            # O corpo é tudo o que vem depois do '|'
            body = last_arg.args[3]
            body = body isa Expr && body.head == :block ? body : Expr(:block, body)
            
            return Expr(:->, Expr(:tuple, params...), translate_blocks(body))
        else
            # Bloco sem parâmetros
            body = length(ex.args) == 1 ? ex.args[1] : Expr(:block, ex.args...)
            return Expr(:->, Expr(:tuple), translate_blocks(body))
        end
    else
        return Expr(ex.head, map(translate_blocks, ex.args)...)
    end
end


# 2. A Macro @send
macro send(receiver, args...)
    rec = translate_blocks(receiver)
    
    # Caso 1: Mensagem Unária pura (ex: @send dog speak)
    if length(args) == 1 && args[1] isa Symbol
        return esc(:( send($rec, $(QuoteNode(args[1]))) ))
    end

    # Caso 2: Mensagem Keyword ou Multi-Keyword
    msg_name = ""
    msg_args = []
    
    for arg in args
        if arg isa QuoteNode && arg.value isa Symbol
            sym_str = string(arg.value)
            if isempty(msg_name)
                msg_name = sym_str
            else
                msg_name *= uppercasefirst(sym_str)
            end
        else
            push!(msg_args, translate_blocks(arg))
        end
    end
    
    # Monta a chamada final à função send
    return esc(:( send($rec, $(QuoteNode(Symbol(msg_name))), $(msg_args...)) ))
end