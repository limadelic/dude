require_relative '../../dudes/dom/store'
require_relative 'exact'
require_relative '../../dudes/no_dude'

module Dude
  module Interface
    module Target
      class NameCheck
        Store = Dudes::Dom::Store
        NoDude = Dudes::NoDude

        def initialize(selectors, registry, known)
          @selectors = selectors
          @registry = registry
          @known = known
        end

        def call
          store = Store.new(@registry)
          names.each { |name| store.verify!(name) }
          pairs.each { |type, name| exact.verify!(type, name) }
          check_known
        end

        private

        def check_known
          unknown = unknown_dude
          raise NoDude.named(unknown, @registry) if unknown
        end

        def names = @selectors.flat_map { |s| s.doms + s.dons }

        def pairs = @selectors.flat_map(&:checks)

        def exact = @exact ||= Exact.new(@registry.known_rows, known_dudes)

        def unknown_dude
          dudes = @selectors.flat_map(&:dudes)
          return if dudes.empty?

          (dudes - known_dudes).first
        end

        def known_dudes = @known_dudes ||= @known.names
      end
    end
  end
end
