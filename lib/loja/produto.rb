module Loja
  class Produto
    attr_reader :sku, :nome, :preco_centavos

    def initialize(sku:, nome:, preco_centavos:)
      raise ArgumentError, "sku em branco" if sku.to_s.strip.empty?
      raise ArgumentError, "nome em branco" if nome.to_s.strip.empty?
      raise ArgumentError, "preco deve ser inteiro em centavos" unless preco_centavos.is_a?(Integer)
      raise ArgumentError, "preco negativo" if preco_centavos.negative?

      @sku = sku.to_s
      @nome = nome.to_s
      @preco_centavos = preco_centavos
      freeze
    end
  end
end
