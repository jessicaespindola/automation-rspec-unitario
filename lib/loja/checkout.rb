module Loja
  class Checkout
    Resultado = Struct.new(:pedido, :recibo, keyword_init: true)

    def initialize(estoque:, pagador:)
      @estoque = estoque
      @pagador = pagador
    end

    # Monta o pedido com as regras reais, reserva o conjunto e so entao cobra.
    # Falha de reserva interrompe antes do pagamento.
    def finalizar(carrinho:, cupom: nil)
      raise CarrinhoVazio if carrinho.vazio?

      pedido = Pedido.new(carrinho: carrinho, cupom: cupom)
      @estoque.reservar_todos(itens_de(pedido))
      recibo = @pagador.cobrar(centavos: pedido.total_centavos, referencia: referencia_de(pedido))
      Resultado.new(pedido: pedido, recibo: recibo)
    end

    private

    def itens_de(pedido)
      pedido.linhas.map { |linha| [linha.produto.sku, linha.quantidade] }
    end

    def referencia_de(pedido)
      pedido.linhas.map { |linha| "#{linha.produto.sku}:#{linha.quantidade}" }.join(",")
    end
  end
end
