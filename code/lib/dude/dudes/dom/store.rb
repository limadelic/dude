require_relative '../../env'
require_relative '../roster/reader'
require_relative '../../refusal'
require_relative 'branch'
require_relative 'jobs/place'

module Dude
  module Dudes
    module Dom
      class Store
        Reader = Roster::Reader
        Place = Jobs::Place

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
            next [] if names.include?(Branch.parent(name))

            [name, *names.select { |fork| Branch.parent(fork) == name }.sort]
          end
        end

        def initialize(registry = Reader.new)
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

        def on_home
          return unless Place.home?(Env.here)

          load.find { Place.home?(_1['path']) }&.dig('name')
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
          Env.expand(dom['path']) if dom['path']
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
          doms[name]['removed'] || doms.dig(Branch.parent(name), 'removed')
        end
      end
    end
  end
end
