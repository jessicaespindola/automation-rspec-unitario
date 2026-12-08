# Testes unitários com Ruby e RSpec

Este laboratório testa uma loja que existe só na memória: produto, carrinho, desconto, estoque e checkout. Nenhum browser abre. Nenhum site é visitado. Cada exemplo chama um objeto Ruby e confere o retorno, o erro ou a mensagem enviada a um colaborador.

O projeto de ponta a ponta em `automation-rspec-e2e` responde "a tela de compra funciona?". Este responde "a regra do desconto e a ordem cobrar-depois-de-reservar estão certas?". Os dois usam RSpec. O que muda é o alvo e o custo.

A comparação completa está em [docs/vantagens-e-desvantagens.md](docs/vantagens-e-desvantagens.md).

## A ideia

Um cliente monta um carrinho. O pedido aplica duas regras:

- 10% quando o subtotal chega a R$ 100,00 (10.000 centavos)
- R$ 5,00 a mais com o cupom `BEMVINDO`, sem distinguir maiúsculas
- o desconto nunca passa do subtotal

O checkout consulta o estoque, reserva e só então cobra. Dinheiro fica em centavos inteiros, para o teste não depender de arredondamento de `Float`.

```
spec/loja/pedido_spec.rb     chama Pedido de verdade
spec/loja/checkout_spec.rb   chama Checkout de verdade
                                 |
                                 +-- double de Estoque
                                 +-- double de Pagador
```

Produto, carrinho, pedido e o estoque em memória são objetos de valor ou estado local. O teste usa o objeto real. Estoque e pagador, na hora do checkout, são a borda com o mundo externo: o exemplo troca essa borda por um double e observa se `reservar` e `cobrar` foram chamados com os argumentos certos.

## Peças do RSpec que este projeto usa

**Example.** Um `it`. Passa ou falha sozinho.

**`described_class`.** Dentro de `RSpec.describe Loja::Produto`, é `Loja::Produto`. O exemplo não repete o nome da classe.

**`let` e `subject`.** Montam os objetos na hora em que o exemplo usa. Um `context` troca só o preço ou o cupom, e o resto do setup continua.

**Matcher.** `eq`, `be_vazio`, `raise_error`, `change`. A falha diz o valor esperado e o valor recebido.

**Double verificador.** `instance_double(Loja::Pagador)` só aceita métodos que existem na classe. Se `cobrar` for renomeado, o teste quebra na hora, em vez de passar chamando um método fantasma.

**`expect(...).to receive`.** Afirma que uma mensagem foi enviada. `not_to receive` afirma que o pagamento não aconteceu quando faltou estoque.

## Como rodar

Ruby 3.2 ou mais novo, o mesmo Ruby do outro laboratório serve.

```powershell
cd C:\PROJETOS\automation-rspec-unitario
bundle install
bundle exec rspec
```

Recortes:

```powershell
bundle exec rspec spec/loja/pedido_spec.rb
bundle exec rspec spec/loja/checkout_spec.rb
bundle exec rake
```

A suíte inteira fica bem abaixo de um segundo. O relatório final lista os exemplos mais lentos (`profile_examples`). Os números da corrida desta máquina estão em [Última execução](#última-execução).

## Mapa

```
lib/loja/produto.rb       sku, nome, preco em centavos
lib/loja/carrinho.rb      soma quantidade e subtotal
lib/loja/pedido.rb        percentual e cupom
lib/loja/estoque.rb       saldo e reserva do conjunto, sem baixa parcial
lib/loja/checkout.rb      reserva, depois cobra
lib/loja/pagador.rb       interface do gateway, sem chamada real
spec/loja/*_spec.rb       um arquivo por classe
```

## Passeio pelo desconto

```ruby
context "a partir de R$ 100,00" do
  let(:preco) { 10_000 }

  it "aplica 10%" do
    expect(pedido.desconto_centavos).to eq(1_000)
    expect(pedido.total_centavos).to eq(9_000)
  end
end
```

O `let(:preco)` deste `context` substitui o preço padrão. O `before` do grupo adiciona a mochila no carrinho com esse preço. O exemplo só lê desconto e total. Não há Chrome, seletor nem rede. Se a conta mudar de 10% para 15%, a falha aponta esta linha e mostra `expected: 1000, got: 1500`.

## Passeio pelo double

No checkout, o teste não quer um gateway de cartão nem um banco de estoque. Ele quer saber se, com uma mochila de R$ 100,00, a cobrança vai a R$ 90,00 e se ela só sai depois da reserva.

```ruby
expect(estoque).to receive(:reservar_todos).with([["mochila", 1]]).ordered
expect(pagador).to receive(:cobrar).with(centavos: 9_000, referencia: "mochila:1").ordered
```

`.ordered` exige essa sequência na borda: uma reserva do conjunto, depois a cobrança. O exemplo ao lado garante o contrário: se `reservar_todos` falha, `cobrar` não é chamado. O teste não espia `disponivel?` nem cada `reservar` interno. Isso fica no `Estoque`, com o objeto real.

O carrinho passado ao checkout é um `Loja::Carrinho` de verdade. Double fica na borda. Dobrar o carrinho esconderia a regra que o teste deveria proteger.

## Cenários

25 exemplos. Cada linha é uma regra que a suíte segura. O arquivo é o lugar para alterar quando a regra mudar.

| Cenário | O que fica travado | Arquivo |
| --- | --- | --- |
| Guarda sku, nome e preço | construtor feliz, preço em centavos inteiros | `spec/loja/produto_spec.rb` |
| Recusa preço negativo | `ArgumentError` | `spec/loja/produto_spec.rb` |
| Recusa preço fracionado | `10.5` não entra; centavo é `Integer` | `spec/loja/produto_spec.rb` |
| Recusa sku em branco | sku só com espaço falha | `spec/loja/produto_spec.rb` |
| Recusa nome em branco | nome só com espaço falha | `spec/loja/produto_spec.rb` |
| Começa vazio | carrinho novo tem subtotal 0 | `spec/loja/carrinho_spec.rb` |
| Soma o mesmo sku | a segunda inclusão soma a quantidade e mantém o primeiro preço | `spec/loja/carrinho_spec.rb` |
| Soma produtos diferentes | mochila + 2 lanternas | `spec/loja/carrinho_spec.rb` |
| Recusa quantidade zero | o carrinho segue vazio | `spec/loja/carrinho_spec.rb` |
| Abaixo de R$ 100,00 | subtotal de 9.999 centavos, desconto 0 | `spec/loja/pedido_spec.rb` |
| A partir de R$ 100,00 | 10.000 centavos viram desconto de 1.000 e total de 9.000 | `spec/loja/pedido_spec.rb` |
| Cupom `bemvindo` | mais 500 centavos, junto com os 10%, sem distinguir maiúsculas | `spec/loja/pedido_spec.rb` |
| Cupom maior que o subtotal | desconto para em 100 centavos; o total fica 0 | `spec/loja/pedido_spec.rb` |
| Cupom desconhecido | `OUTRO` não muda o total | `spec/loja/pedido_spec.rb` |
| Pedido com carrinho vazio | levanta `Loja::CarrinhoVazio` | `spec/loja/pedido_spec.rb` |
| Pedido não segue o carrinho | incluir mais itens depois não altera o pedido já criado | `spec/loja/pedido_spec.rb` |
| Sku desconhecido | saldo 0 e `disponivel?` falso | `spec/loja/estoque_spec.rb` |
| Reservar baixa o saldo | de 5 para 3 ao reservar 2 | `spec/loja/estoque_spec.rb` |
| Reservar além do saldo | `Loja::SemEstoque` e o saldo continua 5 | `spec/loja/estoque_spec.rb` |
| Quantidade inválida no estoque | reservar 0 não mexe no saldo | `spec/loja/estoque_spec.rb` |
| Reserva do conjunto sem baixa parcial | se a lanterna falta, a mochila continua com saldo 5 | `spec/loja/estoque_spec.rb` |
| Mesmo sku somado antes da baixa | 3 + 3 com saldo 5 não reserva nada | `spec/loja/estoque_spec.rb` |
| Checkout feliz | `reservar_todos` e depois cobra 9.000 centavos | `spec/loja/checkout_spec.rb` |
| Reserva que falha | `cobrar` não é chamado | `spec/loja/checkout_spec.rb` |
| Checkout com carrinho vazio | não consulta estoque nem pagador | `spec/loja/checkout_spec.rb` |

## Última execução

Corrida local de 7 de dezembro de 2026, depois da reserva em conjunto. Ruby 3.3.13, Windows, sem browser. Comando `bundle exec rspec`, seed `26656`.

**25 exemplos, 0 falhas.** A suíte levou 0.51443 segundos. Carregar os arquivos levou 2.47 segundos. No projeto de ponta a ponta, cinco fluxos de Chrome levaram 9.99 segundos.

| Grupo | Exemplos | Tempo do grupo | Média |
| --- | --- | --- | --- |
| Checkout | 3 | 0.26417 s | 0.08806 s |
| Carrinho | 4 | 0.06615 s | 0.01654 s |
| Estoque | 6 | 0.06068 s | 0.01011 s |
| Pedido | 7 | 0.04063 s | 0.00580 s |
| Produto | 5 | 0.03882 s | 0.00776 s |

O RSpec lista os 10 mais lentos. Juntos, 0.44764 segundos, 87% da suíte. O primeiro exemplo que monta o double do checkout concentra a maior parte desse tempo.

| Exemplo | Tempo |
| --- | --- |
| Checkout — não cobra quando a reserva falha | 0.25797 s |
| Carrinho — recusa quantidade zero | 0.06308 s |
| Estoque — baixa o saldo ao reservar | 0.05626 s |
| Pedido — abaixo de R$ 100,00 não aplica percentual | 0.02930 s |
| Produto — recusa preço fracionado | 0.01961 s |
| Produto — guarda sku, nome e preço | 0.01627 s |
| Checkout — reserva o conjunto e cobra o total | 0.00186 s |
| Checkout — recusa carrinho vazio | 0.00172 s |
| Pedido — cupom limita o desconto ao subtotal | 0.00087 s |
| Pedido — cupom soma R$ 5,00 ao percentual | 0.00070 s |

Para repetir a ordem: `bundle exec rspec --seed 26656`. O seed repete a ordem dos exemplos, não estes milissegundos.

## Vantagens e desvantagens

**A favor**

- O exemplo descreve uma regra: "a partir de R$ 100,00, aplica 10%".
- A falha é local. Quebrou o cupom, o arquivo é `pedido_spec.rb`, não um PNG de browser.
- A suíte roda em milissegundos e cabe em todo save, sem Chrome.
- O double verificador segura o nome e os argumentos de `cobrar`.
- Dá para testar erro (preço negativo, carrinho vazio, saldo insuficiente) sem montar essa situação na interface.
- O mesmo RSpec do projeto E2E: `describe`, `context`, `it`, `expect`.

**Contra**

- Um teste verde aqui não prova que o botão "Checkout" existe na página. Isso é o trabalho do outro projeto.
- Double demais descreve a implementação. Se a ordem interna mudar e o comportamento visível continuar igual, o teste quebra do mesmo jeito.
- `instance_double` acompanha a classe. Se o gateway real ganhar um argumento obrigatório novo e o double antigo não for atualizado com o uso, a distância aparece só no teste de integração.
- Esta suíte não vê rede, timeout, cookie nem texto da tela.
- Confiança só com o caminho feliz deixa a borda (cupom maior que o subtotal, quantidade zero, reserva que falha) sem rede.

## Exercícios

1. Rode `bundle exec rspec` e leia o tempo no final. Rode de novo `spec/loja/pedido_spec.rb` sozinho.
2. Mude o percentual de 10 para 15 em `lib/loja/pedido.rb` e veja qual exemplo quebra, e com qual mensagem.
3. Renomeie `cobrar` para `cobrar_pedido` só na classe `Pagador` e rode `checkout_spec.rb`. O double verificador deve falhar antes de executar a loja.
4. Acrescente a regra "3 unidades do mesmo sku ganham mais R$ 2,00 de desconto". Escreva o exemplo em `pedido_spec.rb` antes de alterar `Pedido`.
5. No checkout, faça o teste de carrinho vazio passar um double no lugar do `Carrinho` e observe o quanto o exemplo fica mais difícil de ler. Volte para o carrinho real.
