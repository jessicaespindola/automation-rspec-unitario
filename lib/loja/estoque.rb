module Loja
  class Estoque
    def initialize(saldos = {})
      @saldos = saldos.to_h { |sku, quantidade| [sku.to_s, quantidade] }
    end

    def saldo(sku)
      @saldos.fetch(sku.to_s, 0)
    end

    def disponivel?(sku, quantidade)
      saldo(sku) >= quantidade
    end

    def reservar(sku, quantidade)
      raise ArgumentError, "quantidade deve ser positiva" unless quantidade.is_a?(Integer) && quantidade.positive?

      sku = sku.to_s
      raise SemEstoque, sku if saldo(sku) < quantidade

      @saldos[sku] = saldo(sku) - quantidade
      true
    end
  end
end
