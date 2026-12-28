require_relative '../transcript/dude_registry'
require_relative '../refusal'
require_relative 'branch'

module Dude
  module Dom
    def self.parent = Store
    def self.removed(...) = Store.removed(...)
    def self.store(...) = Store.new(...)
    def self.store_class = Store

    class Store
      def self.removed = REMOVED

      EMOJI = /[[\p{So}\uFE0F]&&[^⑂]]/
      REMOVED = '2;9'

      def self.emoji(dom)
        dom['emoji'] || dom['label'].to_s.scan(EMOJI).join
      end

      def self.icon(name, doms)
        return '' if Branch.fork?(name)

        emoji(doms.fetch(name, {}))
      end

      def self.header(dom, text)
        struck(dom, "#{emoji(dom)} #{text}".strip)
      end

      def self.struck(dom, text)
        dom['removed'] ? "\e[#{REMOVED}m#{text}\e[0m" : text
      end

      def self.order(names)
        names.flat_map do |name|
          next [] if names.include?(parent(name))

          [name, *names.select { |fork| parent(fork) == name }.sort]
        end
      end

      def self.parent(name)
        Branch.parent(name)
      end

      def initialize(registry = Transcript::DudeRegistry.new)
        @registry = registry
      end

      def load
        @registry.load
        doms = @registry.all_doms
        self.class.order(doms.keys).map { |name| entry(name, doms) }
      end

      def names
        load.map { |dom| dom['name'] }
      end

      def known?(name)
        names.include?(name)
      end

      def verify!(name)
        raise Refusal, "unknown dom: #{name}" unless known?(name)
      end

      def open!(name)
        verify!(name)
        dom = load.find { |entry| entry['name'] == name }
        raise Refusal, "dom #{name} is removed" if dom['removed']
      end

      def path_of(dom)
        File.expand_path(dom['path']) if dom['path']
      end

      private

      def entry(name, doms)
        dom = doms[name]
        {
          'name' => name,
          'label' => dom['label'],
          'emoji' => self.class.icon(name, doms),
          'path' => path_of(dom),
          'don' => dom['don'],
          'removed' => gone?(name, doms)
        }
      end

      def gone?(name, doms)
        doms[name]['removed'] || doms.dig(self.class.parent(name), 'removed')
      end
    end
  end
end
