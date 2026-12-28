require 'json'
require 'shellwords'
require_relative '../../files'

module Dude
  module Dudes
    module Moves
      def self.new_flags(...) = RenamedFlags.new(...)

      class RenamedFlags
        def initialize(new, homes, agents)
          @new = new
          @homes = homes
          @agents = agents
        end

        def call(flags)
          ['', *flags].each_cons(2).map do |previous, flag|
            renamed(previous, flag)
          end
        end

        def agent(name)
          @agents.fetch(name, name)
        end

        private

        def renamed(previous, flag)
          return @new if previous == '--name'
          return agent(flag) if previous == '--agent'
          return new_home(flag) if previous == '--add-dir'
          return new_settings(flag) if previous == '--settings'

          flag
        end

        def new_settings(text)
          data = Files.data(text)
          return text unless data

          JSON.generate(moved(data))
        end

        def moved(value)
          return rehomed(value) if value.is_a?(String)
          return value.transform_values { moved(_1) } if value.is_a?(Hash)
          return value.map { |item| moved(item) } if value.is_a?(Array)

          value
        end

        def rehomed(text)
          @homes.reduce(text) { |out, (old, new)| move(out, old, new) }
        end

        def move(text, old, new) = text.gsub(escaped(old), escaped(new))

        def escaped(path) = Shellwords.escape("#{path}/")

        def new_home(path)
          old = home_of(path)
          old ? @homes[old] : path
        end

        def home_of(path)
          return path if @homes.key?(path)

          @homes.keys.find { Files.identical?(path, _1) }
        end
      end
    end
  end
end
