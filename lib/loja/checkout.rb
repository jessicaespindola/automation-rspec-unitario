module Loja
  class Checkout
    Resultado = Struct.new(:pedido, :recibo, keyword_init: true)

    def initialize(estoque:, pagador:)
      @estoque = estoque
      @pagador = pagador
    end

    # Confere saldo, monta o pedido, reserva e so entao cobra.
    # Se a reserva falha, o pagamento nao acontece.
    def finalizar(carrinho:, cupom: nil)
      raise CarrinhoVazio if carrinho.vazio?

      carrinho.linhas.each do |linha|
        next if @estoque.disponivel?(linha.produto.sku, linha.quantidade)

        raise SemEstoque, linha.produto.sku
      end

      pedido = Pedido.new(carrinho: carrinho, cupom: cupom)

      carrinho.linhas.each do |linha|
        @estoque.reservar(linha.produto.sku, linha.quantidade)
      end

      recibo = @pagador.cobrar(centavos: pedido.total_centavos, referencia: referencia_de(pedido))
      Resultado.new(pedido: pedido, recibo: recibo)
    end

    private

    def referencia_de(pedido)
      pedido.linhas.map { |linha| "#{linha.produto.sku}:#{linha.quantidade}" }.join(",")
    end
  end
end
