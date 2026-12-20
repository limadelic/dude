require 'json'
require_relative '../transcript/silo_registry'
require_relative 'parentage'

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

      def rename(names, homes)
        write do |data|
          data['silos'] = renamed_silos(data['silos'], names, homes)
          data['doms'].each_value { |row| renamed_don(row, names) }
        end
      end

      private

      def renamed_silos(silos, names, homes)
        silos.to_h do |name, row|
          [names.fetch(name, name), renamed_row(name, row, names, homes)]
        end
      end

      def renamed_row(name, row, names, homes)
        row['parent'] = names[row['parent']] if names.key?(row['parent'])
        row['home'] = homes[row['home']] if homes.key?(row['home'])
        renamed_fork(name, row, names) if row.key?('fork')
        row
      end

      def renamed_fork(name, row, names)
        row['fork'] = fork_of(names[name]) if names.key?(name)
      end

      def fork_of(name)
        name.split(Parentage::MARK, 2).last
      end

      def renamed_don(row, names)
        row['don'] = names[row['don']] if names.key?(row['don'])
      end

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
