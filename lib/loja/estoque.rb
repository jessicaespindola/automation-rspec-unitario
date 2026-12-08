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
      validar_quantidade!(quantidade)
      sku = sku.to_s
      raise SemEstoque, sku unless disponivel?(sku, quantidade)

      baixar(sku, quantidade)
      true
    end

    # Soma o mesmo sku, confere o total e so entao baixa.
    # Se um item nao cabe, nenhum saldo muda.
    def reservar_todos(itens)
      totais = somar(itens)
      raise ArgumentError, "nenhum item para reservar" if totais.empty?

      totais.each { |sku, quantidade| raise SemEstoque, sku unless disponivel?(sku, quantidade) }
      totais.each { |sku, quantidade| baixar(sku, quantidade) }
      true
    end

    private

    def somar(itens)
      itens.each_with_object(Hash.new(0)) do |(sku, quantidade), totais|
        validar_quantidade!(quantidade)
        totais[sku.to_s] += quantidade
      end
    end

    def validar_quantidade!(quantidade)
      return quantidade if quantidade.is_a?(Integer) && quantidade.positive?

      raise ArgumentError, "quantidade deve ser positiva"
    end

    def baixar(sku, quantidade)
      @saldos[sku] = saldo(sku) - quantidade
    end
  end
end
