# Vantagens e desvantagens do teste unitário com RSpec

Isto avalia o RSpec testando objetos Ruby isolados, como neste repositório. O mesmo RSpec, no projeto `automation-rspec-e2e`, dirige o Chrome. As vantagens e os custos mudam com o alvo.

## Veredito

Teste unitário é o lugar certo para regra de negócio: desconto, limite, erro de argumento, ordem "reserva e só então cobra". O retorno chega em milissegundos, a falha aponta a classe, e o double substitui gateway e estoque remoto.

Ele não substitui o teste de ponta a ponta. A suíte verde da loja em memória não abre o Sauce Demo e não clica em "Checkout". Os dois projetos juntos são a pirâmide: muitos exemplos rápidos aqui, poucos fluxos de browser lá.

## Vantagens

### A regra cabe num exemplo

"A partir de R$ 100,00, aplica 10%" é um `context` e um `it` em `spec/loja/pedido_spec.rb`. Quem lê o spec lê a regra, com o número exato em centavos. Não há seletor, texto de botão nem espera de página.

O mesmo formato do E2E (`describe`, `context`, `it`, `expect`) vale aqui. Quem aprendeu um, lê o outro.

### A falha é pequena

Um `eq(1_000)` que recebe `1_500` mostra os dois números e a linha do exemplo. Não há screenshot, driver nem site fora do ar no meio do diagnóstico. O ciclo é: mudar a regra, rodar um arquivo, ler a diferença.

`bundle exec rspec spec/loja/pedido_spec.rb` exercita só o desconto. No E2E, o recorte mais curto ainda sobe um Chrome.

### Dá para testar o que a tela dificulta

Preço negativo, quantidade zero, cupom maior que o subtotal, reserva que estoura no meio. Cada um é um exemplo com `raise_error` ou com `not_to receive(:cobrar)`. Montar esses casos na interface exige dados, usuários e cliques. Aqui eles são um construtor.

O exemplo `change { estoque.saldo("mochila") }.from(5).to(3)` ainda confere que a falha não alterou o saldo. Isso é estado local, visível, sem banco.

### O double corta a borda sem apagar a unidade

`Loja::Checkout` precisa de estoque e de um pagador. No teste, `instance_double` finge os dois. O checkout em si é real: ele decide quando chamar `reservar_todos` e com quantos centavos chamar `cobrar`. A conta de "não baixar um item se o outro não cabe" fica no `Estoque` real, não numa sequência de `disponivel?` e `reservar` espiada pelo checkout.

O double é verificador. Ele consulta os métodos de `Loja::Pagador`. Um typo em `cobrar` quebra o exemplo. Um `double("pagador")` solto aceitaria qualquer nome e o teste continuaria verde.

Carrinho e pedido não são dobrados. São a regra. Dobrar os dois transformaria o teste numa descrição da implementação.

### A suíte cabe no dia a dia

Sem Chrome, sem `BASE_URL`, sem cookie. `bundle exec rspec` roda a pasta inteira antes de um commit. O E2E continua existindo para o caminho que atravessa a tela, e roda com menos frequência.

## Desvantagens

### Verde aqui não é verde na tela

O checkout deste projeto cobra 9.000 centavos depois de reservar. Isso não cria o botão, não preenche o formulário e não mostra "Thank you for your order!". Esse comportamento está no outro repositório, contra o Sauce Demo.

Quem só tem teste unitário publica uma regra certa atrás de uma tela quebrada. Quem só tem E2E espera um minuto para descobrir que 10% virou 15%.

### Double em excesso mente com confiança

`expect(pagador).to receive(:cobrar).with(centavos: 9_000)` trava o argumento. Se o checkout passar a mandar o total em um objeto, o exemplo quebra mesmo com o cliente pagando o valor certo. O `.ordered` deste laboratório é útil porque a ordem reserva-depois-cobra é a regra. Usar `ordered` em todo método interno acopla o teste ao miolo da classe.

O sintoma é uma refatoração segura que derruba dez exemplos. O conserto é voltar a afirmar o resultado (`total_centavos`, erro levantado) e deixar mensagem só na borda.

### O double pode divergir do colaborador real

`instance_double` conhece a interface da classe carregada no processo. Ele não chama o gateway. Se o serviço de pagamento passar a recusar centavos acima de um teto, esta suíte continua verde. Esse teto aparece num teste que atravessa o colaborador de verdade, ou num contrato combinado entre os dois lados.

A classe `Pagador` deste repositório levanta `NotImplementedError` de propósito. Ela documenta a interface. Ela não é uma integração.

### Isolar demais esconde a composição

`Pedido` aplica o percentual. `Checkout` pede o total ao `Pedido` e cobra esse número. O exemplo do checkout que espera `centavos: 9_000` segura essa composição. Se esse exemplo stubbasse também o `Pedido`, o desconto poderia sumir do checkout e a suíte unitária ainda passaria, cada arquivo verde no seu quadrado.

A regra prática usada aqui: objeto de regra é real; serviço externo é double.

### Não vê tempo, rede nem concorrência

Dois checkouts reservando a última mochila ao mesmo tempo não existem neste processo. O `Estoque` é um hash. O teste de `change` prova a conta de um saldo, no mesmo thread. Corrida, timeout e retry ficam para um teste de integração com o estoque real.

## O que fica em cada camada

| Pergunta | Onde responder |
| --- | --- |
| 10% a partir de R$ 100,00? | `spec/loja/pedido_spec.rb` |
| Cupom não deixa o total negativo? | `spec/loja/pedido_spec.rb` |
| Sem saldo, ninguém cobra? | `spec/loja/checkout_spec.rb`, com double |
| O botão de checkout chega na confirmação? | `automation-rspec-e2e`, no browser |
| O gateway de cartão aceita este payload? | um teste de contrato ou integração, fora dos dois laboratórios |

## Como decidir o próximo teste

1. Se a mudança é uma conta, um limite ou um erro de argumento, escreva o exemplo neste projeto, ao lado da classe.
2. Se a mudança é "o usuário vê e conclui", escreva ou ajuste um fluxo curto no projeto E2E.
3. Se a mudança é o formato que outro sistema exige, o double só protege o seu lado. Grave também um exemplo que fale com esse sistema, ou com um contrato fixo.

Um exemplo unitário novo nasce barato. Isso é a vantagem, e também o convite a não transformar detalhe interno em expectativa de mensagem.
