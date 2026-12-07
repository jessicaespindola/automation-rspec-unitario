RSpec.describe Loja::Checkout do
  subject(:checkout) { described_class.new(estoque: estoque, pagador: pagador) }

  let(:estoque) { instance_double(Loja::Estoque) }
  let(:pagador) { instance_double(Loja::Pagador) }
  let(:mochila) { Loja::Produto.new(sku: "mochila", nome: "Mochila", preco_centavos: 10_000) }
  let(:carrinho) { Loja::Carrinho.new.adicionar(mochila) }

  it "reserva o item e cobra o total ja com desconto" do
    allow(estoque).to receive(:disponivel?).with("mochila", 1).and_return(true)
    expect(estoque).to receive(:reservar).with("mochila", 1).ordered
    expect(pagador).to receive(:cobrar)
      .with(centavos: 9_000, referencia: "mochila:1")
      .ordered
      .and_return(Loja::Recibo.new(referencia: "mochila:1", centavos: 9_000))

    resultado = checkout.finalizar(carrinho: carrinho)

    expect(resultado.pedido.total_centavos).to eq(9_000)
    expect(resultado.recibo.centavos).to eq(9_000)
  end

  it "nao reserva nem cobra quando falta saldo" do
    allow(estoque).to receive(:disponivel?).with("mochila", 1).and_return(false)
    expect(estoque).not_to receive(:reservar)
    expect(pagador).not_to receive(:cobrar)

    expect { checkout.finalizar(carrinho: carrinho) }.to raise_error(Loja::SemEstoque)
  end

  it "nao cobra se a reserva falha" do
    allow(estoque).to receive(:disponivel?).and_return(true)
    allow(estoque).to receive(:reservar).and_raise(Loja::SemEstoque, "mochila")
    expect(pagador).not_to receive(:cobrar)

    expect { checkout.finalizar(carrinho: carrinho) }.to raise_error(Loja::SemEstoque)
  end

  it "recusa carrinho vazio sem consultar os colaboradores" do
    expect(estoque).not_to receive(:disponivel?)
    expect(pagador).not_to receive(:cobrar)

    expect { checkout.finalizar(carrinho: Loja::Carrinho.new) }.to raise_error(Loja::CarrinhoVazio)
  end
end
