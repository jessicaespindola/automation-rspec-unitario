RSpec.describe Loja::Carrinho do
  subject(:carrinho) { described_class.new }

  let(:mochila) { Loja::Produto.new(sku: "mochila", nome: "Mochila", preco_centavos: 8_000) }
  let(:lanterna) { Loja::Produto.new(sku: "lanterna", nome: "Lanterna", preco_centavos: 2_500) }

  it "comeca vazio" do
    expect(carrinho).to be_vazio
    expect(carrinho.subtotal_centavos).to eq(0)
  end

  it "soma a quantidade do mesmo sku e mantem o primeiro preco" do
    carrinho.adicionar(mochila, quantidade: 1)
    mesmo_sku_outro_preco = Loja::Produto.new(sku: "mochila", nome: "Mochila", preco_centavos: 1)

    carrinho.adicionar(mesmo_sku_outro_preco, quantidade: 2)

    expect(carrinho.quantidade_de("mochila")).to eq(3)
    expect(carrinho.subtotal_centavos).to eq(24_000)
  end

  it "soma produtos diferentes" do
    carrinho.adicionar(mochila).adicionar(lanterna, quantidade: 2)

    expect(carrinho.subtotal_centavos).to eq(8_000 + (2_500 * 2))
    expect(carrinho.linhas.map { |linha| linha.produto.sku }).to eq(%w[mochila lanterna])
  end

  it "recusa quantidade zero" do
    expect { carrinho.adicionar(mochila, quantidade: 0) }.to raise_error(ArgumentError, /positiva/)
    expect(carrinho).to be_vazio
  end
end
