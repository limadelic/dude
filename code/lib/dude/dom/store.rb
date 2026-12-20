require_relative '../silo/parentage'
require_relative '../transcript/silo_registry'

module Dude
  module Dom
    class Store
      EMOJI = /[[\p{So}\uFE0F]&&[^⑂]]/

      def self.emoji(dom)
        dom['label'].to_s.scan(EMOJI).join
      end

      def self.header(dom, text)
        "#{emoji(dom)} #{text}".strip
      end

      def self.order(names)
        names.flat_map do |name|
          next [] if names.include?(parent(name))

          [name, *names.select { |fork| parent(fork) == name }.sort]
        end
      end

      def self.parent(name)
        Silo::Parentage.new({}).parent(name)
      end

      def initialize(registry = Transcript::SiloRegistry.new)
        @registry = registry
      end

      def load
        @registry.load
        doms = @registry.doms
        self.class.order(doms.keys).map { |name| entry(name, doms[name]) }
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
