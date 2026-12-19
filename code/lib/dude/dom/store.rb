require_relative '../transcript/silo_registry'

module Dude
  module Dom
    class Store
      EMOJI = /[\p{So}\uFE0F]/

      def self.emoji(dom)
        dom['label'].to_s.scan(EMOJI).join
      end

      def self.header(dom, text)
        "#{emoji(dom)} #{text}".strip
      end

      def initialize(registry = Transcript::SiloRegistry.new)
        @registry = registry
      end

      def load
        @registry.load
        @registry.doms.map { |name, dom| entry(name, dom) }
      end

      def names
        load.map { |dom| dom['name'] }
      end

      def known?(name)
        names.include?(name)
      end

      def verify!(name)
        abort "unknown dom: #{name}" unless known?(name)
      end

      def path_of(dom)
        File.expand_path(dom['path']) if dom['path']
      end

      private

      def entry(name, dom)
        {
          'name' => name,
          'label' => dom['label'],
          'path' => path_of(dom),
          'don' => dom['don']
        }
      end
    end
  end
end
