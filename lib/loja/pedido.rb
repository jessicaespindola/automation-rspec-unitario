module Loja
  class Pedido
    LIMITE_DESCONTO_CENTAVOS = 10_000
    DESCONTO_PERCENTUAL = 10
    CUPOM = "BEMVINDO"
    CUPOM_CENTAVOS = 500

    attr_reader :linhas, :cupom

    def initialize(carrinho:, cupom: nil)
      raise CarrinhoVazio if carrinho.vazio?

      @linhas = carrinho.linhas.map { |linha| linha.dup.freeze }.freeze
      @cupom = cupom.to_s.strip
      @cupom = nil if @cupom.empty?
    end

    def subtotal_centavos
      linhas.sum { |linha| linha.produto.preco_centavos * linha.quantidade }
    end

    def desconto_centavos
      [desconto_por_valor + desconto_do_cupom, subtotal_centavos].min
    end

    def total_centavos
      subtotal_centavos - desconto_centavos
    end

    private

    def desconto_por_valor
      return 0 if subtotal_centavos < LIMITE_DESCONTO_CENTAVOS

      (subtotal_centavos * DESCONTO_PERCENTUAL) / 100
    end

    def desconto_do_cupom
      cupom_bemvindo? ? CUPOM_CENTAVOS : 0
    end

    def cupom_bemvindo?
      cupom&.casecmp(CUPOM)&.zero?
    end
  end
end
