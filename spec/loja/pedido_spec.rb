RSpec.describe Loja::Pedido do
  subject(:pedido) { described_class.new(carrinho: carrinho, cupom: cupom) }

  let(:cupom) { nil }
  let(:carrinho) { Loja::Carrinho.new }
  let(:mochila) { Loja::Produto.new(sku: "mochila", nome: "Mochila", preco_centavos: preco) }
  let(:preco) { 8_000 }

  before { carrinho.adicionar(mochila, quantidade: quantidade) }

  let(:quantidade) { 1 }

  describe "desconto por valor" do
    context "abaixo de R$ 100,00" do
      let(:preco) { 9_999 }

      it "nao aplica percentual" do
        expect(pedido.subtotal_centavos).to eq(9_999)
        expect(pedido.desconto_centavos).to eq(0)
        expect(pedido.total_centavos).to eq(9_999)
      end
    end

    context "a partir de R$ 100,00" do
      let(:preco) { 10_000 }

      it "aplica 10%" do
        expect(pedido.desconto_centavos).to eq(1_000)
        expect(pedido.total_centavos).to eq(9_000)
      end
    end
  end

  describe "cupom BEMVINDO" do
    let(:cupom) { "bemvindo" }
    let(:preco) { 10_000 }

    it "soma R$ 5,00 ao percentual, sem distinguir maiusculas" do
      expect(pedido.desconto_centavos).to eq(1_500)
      expect(pedido.total_centavos).to eq(8_500)
    end

    context "quando o cupom vale mais que o subtotal" do
      let(:preco) { 100 }

      it "limita o desconto ao subtotal" do
        expect(pedido.desconto_centavos).to eq(100)
        expect(pedido.total_centavos).to eq(0)
      end
    end
  end

  it "ignora cupom desconhecido" do
    pedido_sem_regra = described_class.new(carrinho: carrinho, cupom: "OUTRO")

    expect(pedido_sem_regra.desconto_centavos).to eq(0)
    expect(pedido_sem_regra.total_centavos).to eq(8_000)
  end

  it "recusa carrinho vazio" do
    expect { described_class.new(carrinho: Loja::Carrinho.new) }.to raise_error(Loja::CarrinhoVazio)
  end

  it "nao acompanha mudanca posterior no carrinho" do
    congelado = described_class.new(carrinho: carrinho)
    carrinho.adicionar(mochila, quantidade: 4)

    expect(congelado.subtotal_centavos).to eq(8_000)
    expect(carrinho.subtotal_centavos).to eq(40_000)
  end
end
