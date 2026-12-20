require 'json'
require_relative '../transcript/silo_registry'

module Dude
  module Silo
    class Roster
      def initialize(path = Transcript::SiloRegistry.path)
        @path = path
      end

      def add(group, name, row)
        write { |data| data[group][name] = row }
      end

      def remove(group, name)
        write { |data| data[group][name]['removed'] = true }
      end

      def restore(group, name)
        write { |data| data[group][name].delete('removed') }
      end

      def move(group, name, dom)
        write { |data| data[group][name]['dom'] = dom }
      end

      private

      def write
        data = JSON.load_file(@path)
        yield data
        temp = "#{@path}.tmp"
        File.write(temp, JSON.pretty_generate(data))
        File.rename(temp, @path)
      end
    end
  end
end
