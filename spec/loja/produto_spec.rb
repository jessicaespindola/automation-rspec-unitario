RSpec.describe Loja::Produto do
  describe ".new" do
    it "guarda sku, nome e preco em centavos" do
      produto = described_class.new(sku: "mochila", nome: "Mochila", preco_centavos: 8_000)

      expect(produto.sku).to eq("mochila")
      expect(produto.nome).to eq("Mochila")
      expect(produto.preco_centavos).to eq(8_000)
    end

    it "recusa preco negativo" do
      expect do
        described_class.new(sku: "mochila", nome: "Mochila", preco_centavos: -1)
      end.to raise_error(ArgumentError, /negativo/)
    end

    it "recusa preco com centavos fracionados" do
      expect do
        described_class.new(sku: "mochila", nome: "Mochila", preco_centavos: 10.5)
      end.to raise_error(ArgumentError, /inteiro/)
    end

    it "recusa sku em branco" do
      expect do
        described_class.new(sku: "  ", nome: "Mochila", preco_centavos: 100)
      end.to raise_error(ArgumentError, /sku/)
    end

    it "recusa nome em branco" do
      expect do
        described_class.new(sku: "mochila", nome: "  ", preco_centavos: 100)
      end.to raise_error(ArgumentError, /nome/)
    end
  end
end
