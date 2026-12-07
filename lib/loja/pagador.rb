module Loja
  # Fronteira com um gateway de pagamento. O teste unitario do Checkout
  # substitui esta classe por um double. A implementacao real ficaria
  # fora da suíte unitaria.
  class Pagador
    def cobrar(centavos:, referencia:)
      raise NotImplementedError, "gateway real cobraria #{centavos} centavos em #{referencia}"
    end
  end
end
