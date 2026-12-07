RSpec.describe Loja::Estoque do
  subject(:estoque) { described_class.new("mochila" => 5) }

  it "informa saldo zero para sku desconhecido" do
    expect(estoque.saldo("ausente")).to eq(0)
    expect(estoque.disponivel?("ausente", 1)).to be(false)
  end

  it "baixa o saldo ao reservar" do
    expect { estoque.reservar("mochila", 2) }
      .to change { estoque.saldo("mochila") }.from(5).to(3)

    expect(estoque.disponivel?("mochila", 3)).to be(true)
    expect(estoque.disponivel?("mochila", 4)).to be(false)
  end

  it "recusa reservar alem do saldo e mantem o numero anterior" do
    expect { estoque.reservar("mochila", 6) }.to raise_error(Loja::SemEstoque) do |erro|
      expect(erro.sku).to eq("mochila")
    end

    expect(estoque.saldo("mochila")).to eq(5)
  end

  it "recusa quantidade invalida" do
    expect { estoque.reservar("mochila", 0) }.to raise_error(ArgumentError, /positiva/)
    expect(estoque.saldo("mochila")).to eq(5)
  end
end
