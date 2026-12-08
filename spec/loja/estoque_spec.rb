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

  it "nao baixa nenhum item se algum nao tem saldo" do
    mochila_e_lanterna = described_class.new("mochila" => 5, "lanterna" => 0)

    expect { mochila_e_lanterna.reservar_todos([["mochila", 1], ["lanterna", 1]]) }
      .to raise_error(Loja::SemEstoque) { |erro| expect(erro.sku).to eq("lanterna") }

    expect(mochila_e_lanterna.saldo("mochila")).to eq(5)
    expect(mochila_e_lanterna.saldo("lanterna")).to eq(0)
  end

  it "soma o mesmo sku antes de decidir se cabe" do
    expect { estoque.reservar_todos([["mochila", 3], ["mochila", 3]]) }
      .to raise_error(Loja::SemEstoque)

    expect(estoque.saldo("mochila")).to eq(5)
  end

  it "recusa quantidade invalida" do
    expect { estoque.reservar("mochila", 0) }.to raise_error(ArgumentError, /positiva/)
    expect(estoque.saldo("mochila")).to eq(5)
  end
end
