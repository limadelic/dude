require 'json'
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

      def initialize(
        registry = Transcript::SiloRegistry.new,
        path = File.expand_path('~/.claude/dude/doms.json')
      )
        @registry = registry
        @path = path
      end

      def load
        return JSON.load_file(@path) if File.exist?(@path)

        seed
      end

      def known?(name)
        (load.map { |dom| dom['name'] } | @registry.doms.keys).include?(name)
      end

      private

      def seed
        @registry.load
        doms = @registry.doms.map { |name, dom| entry(name, dom) }
        File.write(@path, JSON.pretty_generate(doms))
        doms
      end

      def entry(name, dom)
        {
          'name' => name,
          'label' => dom['label'],
          'path' => path_of(dom),
          'don' => dom['don']
        }
      end

      def path_of(dom)
        File.expand_path(dom['path'] || dom['label'].gsub(EMOJI, '').strip)
      end
    end
  end
end
