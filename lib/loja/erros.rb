module Loja
  class CarrinhoVazio < StandardError
    def initialize
      super("carrinho vazio")
    end
  end

  class SemEstoque < StandardError
    attr_reader :sku

    def initialize(sku)
      @sku = sku
      super("sem estoque para #{sku}")
    end
  end
end
