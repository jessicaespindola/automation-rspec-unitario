module Loja
  class Carrinho
    Linha = Struct.new(:produto, :quantidade, keyword_init: true)

    def initialize
      @linhas = {}
    end

    def adicionar(produto, quantidade: 1)
      raise ArgumentError, "produto invalido" unless produto.is_a?(Produto)
      raise ArgumentError, "quantidade deve ser positiva" unless quantidade.is_a?(Integer) && quantidade.positive?

      linha = @linhas[produto.sku]
      if linha
        linha.quantidade += quantidade
      else
        @linhas[produto.sku] = Linha.new(produto: produto, quantidade: quantidade)
      end

      self
    end

    def quantidade_de(sku)
      @linhas[sku.to_s]&.quantidade || 0
    end

    def linhas
      @linhas.values.map(&:dup)
    end

    def vazio?
      @linhas.empty?
    end

    def subtotal_centavos
      @linhas.values.sum { |linha| linha.produto.preco_centavos * linha.quantidade }
    end
  end
end
