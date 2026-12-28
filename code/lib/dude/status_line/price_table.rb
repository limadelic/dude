require_relative '../terminal'
require_relative '../transcript/model_families'
require_relative 'rate_file'

module Dude
  module StatusLine
    def self.price_table(...) = PriceTable.new(...)

    class PriceTable
      def initialize
        @rates = RateFile.new.read
      end

      def cost(model, usage)
        family = model_family(model)
        rates = @rates[family] || fallback(model)
        total_cost(rates, usage)
      end

      private

      def model_family(model)
        Dude::Transcript::ModelFamilies::ALL
          .find { |family_name, _emoji| model.include?(family_name) }
          &.[](0)
      end

      def fallback(model)
        Terminal.warn "Unknown model: #{model}"
        @rates['opus']
      end

      def total_cost(rates, usage)
        input = token_cost(usage, 'input_tokens', rates['input'])
        output = token_cost(usage, 'output_tokens', rates['output'])
        cache_create = write_cost(usage, rates)
        cache_read = read_cost(usage, rates)
        input + output + cache_create + cache_read
      end

      def token_cost(usage, token_key, rate)
        (usage.fetch(token_key, 0) / 1_000_000.0) * rate
      end

      def write_cost(usage, rates)
        token_key = 'cache_creation_input_tokens'
        token_cost(usage, token_key, rates['cache_creation'])
      end

      def read_cost(usage, rates)
        token_cost(usage, 'cache_read_input_tokens', rates['cache_read'])
      end
    end
  end
end
